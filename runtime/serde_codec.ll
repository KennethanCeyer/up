; =============================================================================
; up Built-in Encoding & Structured Ser/De Runtime
; encoding.*, jsonl.*, csv.*, toml.*, yaml.*, xlsx.*, ini.*, xml.*, msgpack.*, cbor.*
; Pure portable LLVM 18 IR; zero external dependencies; 0-byte leak verified.
; =============================================================================


%serde_UpSerdeSB = type { ptr, i64, i64 }
%serde_UpSerdeBytes = type { ptr, i64 }
%serde_UpSerdeJNode = type { i8, i8, i64, double, ptr, ptr, ptr, i64, i64 }
%serde_UpSerdeYCtx = type { ptr, i64, i64, ptr }
%serde_UpSerdeYLine = type { ptr, i64, i32 }

@.serde_str = private unnamed_addr constant [1 x i8] zeroinitializer, align 1
@.serde_str.1 = private unnamed_addr constant [38 x i8] c"encoding.base64Decode: invalid base64\00", align 1
@.serde_str.2 = private unnamed_addr constant [43 x i8] c"encoding.base64DecodeBytes: invalid base64\00", align 1
@.serde_str.3 = private unnamed_addr constant [38 x i8] c"encoding.base32Decode: invalid base32\00", align 1
@.serde_str.4 = private unnamed_addr constant [43 x i8] c"encoding.base32DecodeBytes: invalid base32\00", align 1
@.serde_str.5 = private unnamed_addr constant [38 x i8] c"encoding.base58Decode: invalid base58\00", align 1
@.serde_str.6 = private unnamed_addr constant [43 x i8] c"encoding.base58DecodeBytes: invalid base58\00", align 1
@.serde_str.7 = private unnamed_addr constant [32 x i8] c"encoding.hexDecode: invalid hex\00", align 1
@.serde_str.8 = private unnamed_addr constant [37 x i8] c"encoding.hexDecodeBytes: invalid hex\00", align 1
@.serde_str.9 = private unnamed_addr constant [5 x i8] c"%lld\00", align 1
@.serde_str.10 = private unnamed_addr constant [6 x i8] c"%.15g\00", align 1
@.serde_str.11 = private unnamed_addr constant [5 x i8] c"true\00", align 1
@.serde_str.12 = private unnamed_addr constant [6 x i8] c"false\00", align 1
@.serde_str.13 = private unnamed_addr constant [6 x i8] c"&amp;\00", align 1
@.serde_str.14 = private unnamed_addr constant [5 x i8] c"&lt;\00", align 1
@.serde_str.15 = private unnamed_addr constant [5 x i8] c"&gt;\00", align 1
@.serde_str.16 = private unnamed_addr constant [7 x i8] c"&quot;\00", align 1
@.serde_str.17 = private unnamed_addr constant [6 x i8] c"&#39;\00", align 1
@.serde_str.18 = private unnamed_addr constant [40 x i8] c"encoding.varintDecode: truncated varint\00", align 1
@.serde_str.19 = private unnamed_addr constant [31 x i8] c"jsonl.parse: invalid JSON line\00", align 1
@.serde_str.20 = private unnamed_addr constant [41 x i8] c"jsonl.parse: trailing characters on line\00", align 1
@.serde_str.21 = private unnamed_addr constant [2 x i8] c"\09\00", align 1
@.serde_str.22 = private unnamed_addr constant [4 x i8] c" = \00", align 1
@.serde_str.23 = private unnamed_addr constant [3 x i8] c"]\0A\00", align 1
@.serde_str.24 = private unnamed_addr constant [32 x i8] c"xml.parse: invalid XML document\00", align 1
@.serde_str.25 = private unnamed_addr constant [4 x i8] c"---\00", align 1
@.serde_str.26 = private unnamed_addr constant [4 x i8] c"...\00", align 1
@.serde_str.27 = private unnamed_addr constant [41 x i8] c"msgpack.decode: invalid MessagePack data\00", align 1
@.serde_str.28 = private unnamed_addr constant [31 x i8] c"cbor.decode: invalid CBOR data\00", align 1
@.serde_str.29 = private unnamed_addr constant [5 x i8] c"data\00", align 1
@.serde_str.30 = private unnamed_addr constant [7 x i8] c"sheets\00", align 1
@.serde_str.31 = private unnamed_addr constant [70 x i8] c"xlsx.write: expected Json object mapping sheet names to 2D row arrays\00", align 1
@.serde_str.32 = private unnamed_addr constant [7 x i8] c"Sheet1\00", align 1
@.serde_str.33 = private unnamed_addr constant [65 x i8] c"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_\00", align 1
@.serde_str.34 = private unnamed_addr constant [65 x i8] c"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/\00", align 1
@.serde_str.35 = private unnamed_addr constant [33 x i8] c"ABCDEFGHIJKLMNOPQRSTUVWXYZ234567\00", align 1
@.serde_str.36 = private unnamed_addr constant [59 x i8] c"123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz\00", align 1
@.serde_str.37 = private unnamed_addr constant [17 x i8] c"0123456789abcdef\00", align 1
@.serde_str.38 = private unnamed_addr constant [17 x i8] c"0123456789ABCDEF\00", align 1
@.serde_str.39 = private unnamed_addr constant [7 x i8] c"&apos;\00", align 1
@.serde_str.40 = private unnamed_addr constant [3 x i8] c"\22\22\00", align 1
@.serde_str.41 = private unnamed_addr constant [5 x i8] c"null\00", align 1
@.serde_str.42 = private unnamed_addr constant [5 x i8] c"True\00", align 1
@.serde_str.43 = private unnamed_addr constant [5 x i8] c"TRUE\00", align 1
@.serde_str.44 = private unnamed_addr constant [6 x i8] c"False\00", align 1
@.serde_str.45 = private unnamed_addr constant [6 x i8] c"FALSE\00", align 1
@.serde_str.46 = private unnamed_addr constant [4 x i8] c"tag\00", align 1
@.serde_str.47 = private unnamed_addr constant [10 x i8] c"<![CDATA[\00", align 1
@.serde_str.48 = private unnamed_addr constant [6 x i8] c"attrs\00", align 1
@.serde_str.49 = private unnamed_addr constant [5 x i8] c"text\00", align 1
@.serde_str.50 = private unnamed_addr constant [9 x i8] c"children\00", align 1
@.serde_str.51 = private unnamed_addr constant [3 x i8] c"=\22\00", align 1
@.serde_str.52 = private unnamed_addr constant [3 x i8] c"/>\00", align 1
@.serde_str.53 = private unnamed_addr constant [3 x i8] c"</\00", align 1
@.serde_str.54 = private unnamed_addr constant [3 x i8] c"[[\00", align 1
@.serde_str.55 = private unnamed_addr constant [4 x i8] c"]]\0A\00", align 1
@.serde_str.56 = private unnamed_addr constant [3 x i8] c"\\\22\00", align 1
@.serde_str.57 = private unnamed_addr constant [3 x i8] c"\\\\\00", align 1
@.serde_str.58 = private unnamed_addr constant [3 x i8] c"\\n\00", align 1
@.serde_str.59 = private unnamed_addr constant [3 x i8] c"\\r\00", align 1
@.serde_str.60 = private unnamed_addr constant [3 x i8] c"\\t\00", align 1
@.serde_str.61 = private unnamed_addr constant [3 x i8] c", \00", align 1
@.serde_str.62 = private unnamed_addr constant [3 x i8] c"{ \00", align 1
@.serde_str.63 = private unnamed_addr constant [3 x i8] c" }\00", align 1
@.serde_str.64 = private unnamed_addr constant [3 x i8] c"[]\00", align 1
@.serde_str.65 = private unnamed_addr constant [3 x i8] c"- \00", align 1
@.serde_str.66 = private unnamed_addr constant [3 x i8] c"{}\00", align 1
@.serde_str.67 = private unnamed_addr constant [3 x i8] c":\0A\00", align 1
@.serde_str.68 = private unnamed_addr constant [3 x i8] c": \00", align 1
@.serde_str.69 = private unnamed_addr constant [2 x i8] c"~\00", align 1
@.serde_str.70 = private unnamed_addr constant [21 x i8] c"xl/sharedStrings.xml\00", align 1
@.serde_str.71 = private unnamed_addr constant [27 x i8] c"xl/_rels/workbook.xml.rels\00", align 1
@.serde_str.72 = private unnamed_addr constant [3 x i8] c"Id\00", align 1
@.serde_str.73 = private unnamed_addr constant [7 x i8] c"Target\00", align 1
@.serde_str.74 = private unnamed_addr constant [16 x i8] c"xl/workbook.xml\00", align 1
@.serde_str.75 = private unnamed_addr constant [5 x i8] c"name\00", align 1
@.serde_str.76 = private unnamed_addr constant [5 x i8] c"r:id\00", align 1
@.serde_str.77 = private unnamed_addr constant [3 x i8] c"%s\00", align 1
@.serde_str.78 = private unnamed_addr constant [4 x i8] c"xl/\00", align 1
@.serde_str.79 = private unnamed_addr constant [6 x i8] c"xl/%s\00", align 1
@.serde_str.80 = private unnamed_addr constant [28 x i8] c"xl/worksheets/sheet%lld.xml\00", align 1
@.serde_str.81 = private unnamed_addr constant [10 x i8] c"sheetData\00", align 1
@.serde_str.82 = private unnamed_addr constant [2 x i8] c"r\00", align 1
@.serde_str.83 = private unnamed_addr constant [2 x i8] c"t\00", align 1
@.serde_str.84 = private unnamed_addr constant [2 x i8] c"v\00", align 1
@.serde_str.85 = private unnamed_addr constant [3 x i8] c"is\00", align 1
@.serde_str.86 = private unnamed_addr constant [2 x i8] c"s\00", align 1
@.serde_str.87 = private unnamed_addr constant [10 x i8] c"inlineStr\00", align 1
@.serde_str.88 = private unnamed_addr constant [2 x i8] c"b\00", align 1
@.serde_str.89 = private unnamed_addr constant [4 x i8] c"str\00", align 1
@.serde_str.90 = private unnamed_addr constant [2 x i8] c"e\00", align 1
@.serde_str.91 = private unnamed_addr constant [536 x i8] c"<?xml version=\221.0\22 encoding=\22UTF-8\22 standalone=\22yes\22?><Types xmlns=\22http://schemas.openxmlformats.org/package/2006/content-types\22><Default Extension=\22rels\22 ContentType=\22application/vnd.openxmlformats-package.relationships+xml\22/><Default Extension=\22xml\22 ContentType=\22application/xml\22/><Override PartName=\22/xl/workbook.xml\22 ContentType=\22application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\22/><Override PartName=\22/xl/styles.xml\22 ContentType=\22application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml\22/>\00", align 1
@.serde_str.92 = private unnamed_addr constant [140 x i8] c"<Override PartName=\22/xl/worksheets/sheet%lld.xml\22 ContentType=\22application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\22/>\00", align 1
@.serde_str.93 = private unnamed_addr constant [9 x i8] c"</Types>\00", align 1
@.serde_str.94 = private unnamed_addr constant [20 x i8] c"[Content_Types].xml\00", align 1
@.serde_str.95 = private unnamed_addr constant [12 x i8] c"_rels/.rels\00", align 1
@.serde_str.96 = private unnamed_addr constant [296 x i8] c"<?xml version=\221.0\22 encoding=\22UTF-8\22 standalone=\22yes\22?><Relationships xmlns=\22http://schemas.openxmlformats.org/package/2006/relationships\22><Relationship Id=\22rId1\22 Type=\22http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\22 Target=\22xl/workbook.xml\22/></Relationships>\00", align 1
@.serde_str.97 = private unnamed_addr constant [14 x i8] c"xl/styles.xml\00", align 1
@.serde_str.98 = private unnamed_addr constant [460 x i8] c"<?xml version=\221.0\22 encoding=\22UTF-8\22 standalone=\22yes\22?><styleSheet xmlns=\22http://schemas.openxmlformats.org/spreadsheetml/2006/main\22><fonts count=\221\22><font><sz val=\2211\22/><name val=\22Calibri\22/></font></fonts><fills count=\221\22><fill><patternFill patternType=\22none\22/></fill></fills><borders count=\221\22><border><left/><right/><top/><bottom/><diagonal/></border></borders><cellXfs count=\221\22><xf numFmtId=\220\22 fontId=\220\22 fillId=\220\22 borderId=\220\22/></cellXfs></styleSheet>\00", align 1
@.serde_str.99 = private unnamed_addr constant [218 x i8] c"<?xml version=\221.0\22 encoding=\22UTF-8\22 standalone=\22yes\22?><workbook xmlns=\22http://schemas.openxmlformats.org/spreadsheetml/2006/main\22 xmlns:r=\22http://schemas.openxmlformats.org/officeDocument/2006/relationships\22><sheets>\00", align 1
@.serde_str.100 = private unnamed_addr constant [140 x i8] c"<?xml version=\221.0\22 encoding=\22UTF-8\22 standalone=\22yes\22?><Relationships xmlns=\22http://schemas.openxmlformats.org/package/2006/relationships\22>\00", align 1
@.serde_str.101 = private unnamed_addr constant [14 x i8] c"<sheet name=\22\00", align 1
@.serde_str.102 = private unnamed_addr constant [34 x i8] c"\22 sheetId=\22%lld\22 r:id=\22rId%lld\22/>\00", align 1
@.serde_str.103 = private unnamed_addr constant [148 x i8] c"<Relationship Id=\22rId%lld\22 Type=\22http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\22 Target=\22worksheets/sheet%lld.xml\22/>\00", align 1
@.serde_str.104 = private unnamed_addr constant [144 x i8] c"<?xml version=\221.0\22 encoding=\22UTF-8\22 standalone=\22yes\22?><worksheet xmlns=\22http://schemas.openxmlformats.org/spreadsheetml/2006/main\22><sheetData>\00", align 1
@.serde_str.105 = private unnamed_addr constant [15 x i8] c"<row r=\22%lld\22>\00", align 1
@.serde_str.106 = private unnamed_addr constant [30 x i8] c"<c r=\22%s%lld\22><v>%lld</v></c>\00", align 1
@.serde_str.107 = private unnamed_addr constant [31 x i8] c"<c r=\22%s%lld\22><v>%.15g</v></c>\00", align 1
@.serde_str.108 = private unnamed_addr constant [34 x i8] c"<c r=\22%s%lld\22 t=\22b\22><v>%d</v></c>\00", align 1
@.serde_str.109 = private unnamed_addr constant [36 x i8] c"<c r=\22%s%lld\22 t=\22inlineStr\22><is><t>\00", align 1
@.serde_str.110 = private unnamed_addr constant [14 x i8] c"</t></is></c>\00", align 1
@.serde_str.111 = private unnamed_addr constant [7 x i8] c"</row>\00", align 1
@.serde_str.112 = private unnamed_addr constant [25 x i8] c"</sheetData></worksheet>\00", align 1
@.serde_str.113 = private unnamed_addr constant [21 x i8] c"</sheets></workbook>\00", align 1
@.serde_str.114 = private unnamed_addr constant [147 x i8] c"<Relationship Id=\22rId%lld\22 Type=\22http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles\22 Target=\22styles.xml\22/></Relationships>\00", align 1

; Function Attrs: nounwind optsize
define internal ptr @up_enc_b64_enc_str(ptr noundef readonly %0) unnamed_addr {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %5, label %3

3:                                                ; preds = %1
  %4 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %5

5:                                                ; preds = %1, %3
  %6 = phi ptr [ @.serde_str, %1 ], [ %0, %3 ]
  %7 = phi i64 [ 0, %1 ], [ %4, %3 ]
  %8 = tail call fastcc ptr @up_enc_int_b64_enc(ptr noundef nonnull %6, i64 noundef %7, i32 noundef 0)
  ret ptr %8
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_enc_int_b64_enc(ptr nocapture noundef readonly %0, i64 noundef %1, i32 noundef %2) unnamed_addr {
  %4 = alloca %serde_UpSerdeSB, align 8
  %5 = icmp eq i32 %2, 0
  %6 = select i1 %5, ptr @.serde_str.34, ptr @.serde_str.33
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %4)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %4, i8 0, i64 24, i1 false)
  %7 = add i64 %1, 2
  %8 = udiv i64 %7, 3
  %9 = shl i64 %8, 2
  %10 = or disjoint i64 %9, 1
  %11 = call fastcc i32 @up_serde_int_sb_res(ptr noundef nonnull %4, i64 noundef %10)
  %12 = icmp ult i64 %1, 3
  br i1 %12, label %49, label %13

13:                                               ; preds = %3, %13
  %14 = phi i64 [ %47, %13 ], [ 3, %3 ]
  %15 = phi i64 [ %14, %13 ], [ 0, %3 ]
  %16 = getelementptr inbounds i8, ptr %0, i64 %15
  %17 = load i8, ptr %16, align 1
  %18 = zext i8 %17 to i32
  %19 = shl nuw nsw i32 %18, 16
  %20 = getelementptr i8, ptr %16, i64 1
  %21 = load i8, ptr %20, align 1
  %22 = zext i8 %21 to i32
  %23 = shl nuw nsw i32 %22, 8
  %24 = getelementptr i8, ptr %16, i64 2
  %25 = load i8, ptr %24, align 1
  %26 = zext i8 %25 to i32
  %27 = or disjoint i32 %23, %26
  %28 = or disjoint i32 %23, %19
  %29 = lshr i32 %18, 2
  %30 = zext nneg i32 %29 to i64
  %31 = getelementptr inbounds i8, ptr %6, i64 %30
  %32 = load i8, ptr %31, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext %32)
  %33 = lshr i32 %28, 12
  %34 = and i32 %33, 63
  %35 = zext nneg i32 %34 to i64
  %36 = getelementptr inbounds i8, ptr %6, i64 %35
  %37 = load i8, ptr %36, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext %37)
  %38 = lshr i32 %27, 6
  %39 = and i32 %38, 63
  %40 = zext nneg i32 %39 to i64
  %41 = getelementptr inbounds i8, ptr %6, i64 %40
  %42 = load i8, ptr %41, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext %42)
  %43 = and i32 %26, 63
  %44 = zext nneg i32 %43 to i64
  %45 = getelementptr inbounds i8, ptr %6, i64 %44
  %46 = load i8, ptr %45, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext %46)
  %47 = add i64 %14, 3
  %48 = icmp ugt i64 %47, %1
  br i1 %48, label %49, label %13

49:                                               ; preds = %13, %3
  %50 = phi i64 [ 0, %3 ], [ %14, %13 ]
  %51 = icmp ult i64 %50, %1
  br i1 %51, label %52, label %85

52:                                               ; preds = %49
  %53 = getelementptr inbounds i8, ptr %0, i64 %50
  %54 = load i8, ptr %53, align 1
  %55 = zext i8 %54 to i32
  %56 = shl nuw nsw i32 %55, 16
  %57 = add nuw i64 %50, 1
  %58 = icmp ult i64 %57, %1
  br i1 %58, label %59, label %65

59:                                               ; preds = %52
  %60 = getelementptr inbounds i8, ptr %0, i64 %57
  %61 = load i8, ptr %60, align 1
  %62 = zext i8 %61 to i32
  %63 = shl nuw nsw i32 %62, 8
  %64 = or disjoint i32 %63, %56
  br label %65

65:                                               ; preds = %59, %52
  %66 = phi i32 [ %64, %59 ], [ %56, %52 ]
  %67 = lshr i32 %66, 18
  %68 = zext nneg i32 %67 to i64
  %69 = getelementptr inbounds i8, ptr %6, i64 %68
  %70 = load i8, ptr %69, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext %70)
  %71 = lshr i32 %66, 12
  %72 = and i32 %71, 63
  %73 = zext nneg i32 %72 to i64
  %74 = getelementptr inbounds i8, ptr %6, i64 %73
  %75 = load i8, ptr %74, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext %75)
  br i1 %58, label %76, label %82

76:                                               ; preds = %65
  %77 = lshr i32 %66, 6
  %78 = and i32 %77, 63
  %79 = zext nneg i32 %78 to i64
  %80 = getelementptr inbounds i8, ptr %6, i64 %79
  %81 = load i8, ptr %80, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext %81)
  br i1 %5, label %84, label %85

82:                                               ; preds = %65
  br i1 %5, label %83, label %85

83:                                               ; preds = %82
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext 61)
  br label %84

84:                                               ; preds = %76, %83
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext 61)
  br label %85

85:                                               ; preds = %84, %76, %82, %49
  %86 = load ptr, ptr %4, align 8
  %87 = icmp eq ptr %86, null
  %88 = select i1 %87, ptr @.serde_str, ptr %86
  %89 = getelementptr inbounds %serde_UpSerdeSB, ptr %4, i64 0, i32 1
  %90 = load i64, ptr %89, align 8
  %91 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %88, i64 noundef %90)
  tail call void @free(ptr noundef %86)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %4)
  ret ptr %91
}

; Function Attrs: mustprogress nofree nounwind optsize willreturn memory(argmem: read)

; Function Attrs: nounwind optsize
define internal ptr @up_enc_b64_enc_bytes(i64 noundef %0) unnamed_addr {
  %2 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %serde_UpSerdeBytes, ptr %2, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = tail call fastcc ptr @up_enc_int_b64_enc(ptr noundef %3, i64 noundef %5, i32 noundef 0)
  ret ptr %6
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr nocapture)

; Function Attrs: optsize

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr nocapture)

; Function Attrs: nounwind optsize
define internal ptr @up_enc_b64_dec_str(ptr noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = call fastcc i32 @up_enc_int_b64_dec(ptr noundef %0, ptr noundef nonnull %2)
  %4 = icmp eq i32 %3, 0
  %5 = load ptr, ptr %2, align 8
  br i1 %4, label %6, label %8

6:                                                ; preds = %1
  tail call void @free(ptr noundef %5)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.1, i32 noundef 0, i32 noundef 0)
  %7 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.serde_str, i64 noundef 0)
  br label %14

8:                                                ; preds = %1
  %9 = icmp eq ptr %5, null
  %10 = select i1 %9, ptr @.serde_str, ptr %5
  %11 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %12 = load i64, ptr %11, align 8
  %13 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %10, i64 noundef %12)
  tail call void @free(ptr noundef %5)
  br label %14

14:                                               ; preds = %8, %6
  %15 = phi ptr [ %13, %8 ], [ %7, %6 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %15
}

; Function Attrs: mustprogress nocallback nofree nounwind willreturn memory(argmem: write)

; Function Attrs: nounwind optsize
define internal fastcc i32 @up_enc_int_b64_dec(ptr noundef readonly %0, ptr nocapture noundef %1) unnamed_addr {
  %3 = icmp eq ptr %0, null
  br i1 %3, label %51, label %4

4:                                                ; preds = %2
  %5 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %51, label %7

7:                                                ; preds = %4, %42
  %8 = phi i1 [ %46, %42 ], [ false, %4 ]
  %9 = phi i32 [ %44, %42 ], [ 0, %4 ]
  %10 = phi i64 [ %45, %42 ], [ 0, %4 ]
  %11 = phi i32 [ %43, %42 ], [ 0, %4 ]
  %12 = getelementptr inbounds i8, ptr %0, i64 %10
  %13 = load i8, ptr %12, align 1
  switch i8 %13, label %14 [
    i8 61, label %42
    i8 32, label %42
    i8 13, label %42
    i8 10, label %42
    i8 9, label %42
  ]

14:                                               ; preds = %7
  %15 = zext i8 %13 to i32
  %16 = add i8 %13, -65
  %17 = icmp ult i8 %16, 26
  br i1 %17, label %28, label %18

18:                                               ; preds = %14
  %19 = add i8 %13, -97
  %20 = icmp ult i8 %19, 26
  br i1 %20, label %28, label %21

21:                                               ; preds = %18
  %22 = add i8 %13, -48
  %23 = icmp ult i8 %22, 10
  br i1 %23, label %24, label %26

24:                                               ; preds = %21
  %25 = add nuw nsw i32 %15, 4
  br label %32

26:                                               ; preds = %21
  switch i8 %13, label %48 [
    i8 45, label %32
    i8 43, label %32
    i8 95, label %27
    i8 47, label %27
  ]

27:                                               ; preds = %26, %26
  br label %32

28:                                               ; preds = %18, %14
  %29 = phi i32 [ -65, %14 ], [ -71, %18 ]
  %30 = add nsw i32 %29, %15
  %31 = icmp slt i32 %30, 0
  br i1 %31, label %48, label %32

32:                                               ; preds = %27, %26, %26, %24, %28
  %33 = phi i32 [ %30, %28 ], [ 63, %27 ], [ 62, %26 ], [ 62, %26 ], [ %25, %24 ]
  %34 = shl i32 %9, 6
  %35 = or i32 %33, %34
  %36 = add nsw i32 %11, 6
  %37 = icmp sgt i32 %11, 1
  br i1 %37, label %38, label %42

38:                                               ; preds = %32
  %39 = add nsw i32 %11, -2
  %40 = lshr i32 %35, %39
  %41 = trunc i32 %40 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %1, i8 noundef signext %41)
  br label %42

42:                                               ; preds = %7, %7, %7, %7, %7, %38, %32
  %43 = phi i32 [ %36, %32 ], [ %39, %38 ], [ %11, %7 ], [ %11, %7 ], [ %11, %7 ], [ %11, %7 ], [ %11, %7 ]
  %44 = phi i32 [ %35, %32 ], [ %35, %38 ], [ %9, %7 ], [ %9, %7 ], [ %9, %7 ], [ %9, %7 ], [ %9, %7 ]
  %45 = add nuw i64 %10, 1
  %46 = icmp uge i64 %45, %5
  %47 = icmp eq i64 %45, %5
  br i1 %47, label %48, label %7

48:                                               ; preds = %26, %28, %42
  %49 = phi i1 [ %46, %42 ], [ %8, %28 ], [ %8, %26 ]
  %50 = zext i1 %49 to i32
  br label %51

51:                                               ; preds = %2, %48, %4
  %52 = phi i32 [ 1, %4 ], [ %50, %48 ], [ 1, %2 ]
  ret i32 %52
}

; Function Attrs: mustprogress nounwind optsize willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal i64 @up_enc_b64_dec_bytes(ptr noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = call fastcc i32 @up_enc_int_b64_dec(ptr noundef %0, ptr noundef nonnull %2)
  %4 = icmp eq i32 %3, 0
  %5 = load ptr, ptr %2, align 8
  br i1 %4, label %6, label %7

6:                                                ; preds = %1
  tail call void @free(ptr noundef %5)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.2, i32 noundef 0, i32 noundef 0)
  br label %11

7:                                                ; preds = %1
  %8 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %9 = load i64, ptr %8, align 8
  %10 = tail call fastcc i64 @up_serde_int_bytes_from(ptr noundef %5, i64 noundef %9)
  tail call void @free(ptr noundef %5)
  br label %11

11:                                               ; preds = %7, %6
  %12 = phi i64 [ %10, %7 ], [ 0, %6 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %12
}

; Function Attrs: nounwind optsize
define internal fastcc i64 @up_serde_int_bytes_from(ptr nocapture noundef readonly %0, i64 noundef %1) unnamed_addr {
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
define internal ptr @up_enc_b64url_enc_str(ptr noundef readonly %0) unnamed_addr {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %5, label %3

3:                                                ; preds = %1
  %4 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %5

5:                                                ; preds = %1, %3
  %6 = phi ptr [ @.serde_str, %1 ], [ %0, %3 ]
  %7 = phi i64 [ 0, %1 ], [ %4, %3 ]
  %8 = tail call fastcc ptr @up_enc_int_b64_enc(ptr noundef nonnull %6, i64 noundef %7, i32 noundef 1)
  ret ptr %8
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_b64url_enc_bytes(i64 noundef %0) unnamed_addr {
  %2 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %serde_UpSerdeBytes, ptr %2, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = tail call fastcc ptr @up_enc_int_b64_enc(ptr noundef %3, i64 noundef %5, i32 noundef 1)
  ret ptr %6
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_b64url_dec_str(ptr noundef %0) unnamed_addr {
  %2 = tail call ptr @up_enc_b64_dec_str(ptr noundef %0)
  ret ptr %2
}

; Function Attrs: nounwind optsize
define internal i64 @up_enc_b64url_dec_bytes(ptr noundef %0) unnamed_addr {
  %2 = tail call i64 @up_enc_b64_dec_bytes(ptr noundef %0)
  ret i64 %2
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_b32_enc_str(ptr noundef readonly %0) unnamed_addr {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %5, label %3

3:                                                ; preds = %1
  %4 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %5

5:                                                ; preds = %1, %3
  %6 = phi ptr [ @.serde_str, %1 ], [ %0, %3 ]
  %7 = phi i64 [ 0, %1 ], [ %4, %3 ]
  %8 = tail call fastcc ptr @up_enc_int_b32_enc(ptr noundef nonnull %6, i64 noundef %7)
  ret ptr %8
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_enc_int_b32_enc(ptr nocapture noundef readonly %0, i64 noundef %1) unnamed_addr {
  %3 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %4 = icmp eq i64 %1, 0
  br i1 %4, label %38, label %7

5:                                                ; preds = %27
  %6 = icmp sgt i32 %28, 0
  br i1 %6, label %31, label %38

7:                                                ; preds = %2, %27
  %8 = phi i64 [ %29, %27 ], [ 0, %2 ]
  %9 = phi i32 [ %28, %27 ], [ 0, %2 ]
  %10 = phi i32 [ %15, %27 ], [ 0, %2 ]
  %11 = shl i32 %10, 8
  %12 = getelementptr inbounds i8, ptr %0, i64 %8
  %13 = load i8, ptr %12, align 1
  %14 = zext i8 %13 to i32
  %15 = or disjoint i32 %11, %14
  %16 = add nsw i32 %9, 8
  %17 = icmp sgt i32 %9, -4
  br i1 %17, label %18, label %27

18:                                               ; preds = %7, %18
  %19 = phi i32 [ %20, %18 ], [ %16, %7 ]
  %20 = add nsw i32 %19, -5
  %21 = lshr i32 %15, %20
  %22 = and i32 %21, 31
  %23 = zext nneg i32 %22 to i64
  %24 = getelementptr inbounds i8, ptr @.serde_str.35, i64 %23
  %25 = load i8, ptr %24, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext %25)
  %26 = icmp ugt i32 %19, 9
  br i1 %26, label %18, label %27

27:                                               ; preds = %18, %7
  %28 = phi i32 [ %16, %7 ], [ %20, %18 ]
  %29 = add nuw i64 %8, 1
  %30 = icmp eq i64 %29, %1
  br i1 %30, label %5, label %7

31:                                               ; preds = %5
  %32 = sub nuw nsw i32 5, %28
  %33 = shl i32 %14, %32
  %34 = and i32 %33, 31
  %35 = zext nneg i32 %34 to i64
  %36 = getelementptr inbounds i8, ptr @.serde_str.35, i64 %35
  %37 = load i8, ptr %36, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext %37)
  br label %38

38:                                               ; preds = %2, %31, %5
  %39 = getelementptr inbounds %serde_UpSerdeSB, ptr %3, i64 0, i32 1
  %40 = load i64, ptr %39, align 8
  %41 = and i64 %40, 7
  %42 = icmp eq i64 %41, 0
  br i1 %42, label %47, label %43

43:                                               ; preds = %38, %43
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext 61)
  %44 = load i64, ptr %39, align 8
  %45 = and i64 %44, 7
  %46 = icmp eq i64 %45, 0
  br i1 %46, label %47, label %43

47:                                               ; preds = %43, %38
  %48 = phi i64 [ %40, %38 ], [ %44, %43 ]
  %49 = load ptr, ptr %3, align 8
  %50 = icmp eq ptr %49, null
  %51 = select i1 %50, ptr @.serde_str, ptr %49
  %52 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %51, i64 noundef %48)
  tail call void @free(ptr noundef %49)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  ret ptr %52
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_b32_enc_bytes(i64 noundef %0) unnamed_addr {
  %2 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %serde_UpSerdeBytes, ptr %2, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = tail call fastcc ptr @up_enc_int_b32_enc(ptr noundef %3, i64 noundef %5)
  ret ptr %6
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_b32_dec_str(ptr noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = call fastcc i32 @up_enc_int_b32_dec(ptr noundef %0, ptr noundef nonnull %2)
  %4 = icmp eq i32 %3, 0
  %5 = load ptr, ptr %2, align 8
  br i1 %4, label %6, label %8

6:                                                ; preds = %1
  tail call void @free(ptr noundef %5)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.3, i32 noundef 0, i32 noundef 0)
  %7 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.serde_str, i64 noundef 0)
  br label %14

8:                                                ; preds = %1
  %9 = icmp eq ptr %5, null
  %10 = select i1 %9, ptr @.serde_str, ptr %5
  %11 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %12 = load i64, ptr %11, align 8
  %13 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %10, i64 noundef %12)
  tail call void @free(ptr noundef %5)
  br label %14

14:                                               ; preds = %8, %6
  %15 = phi ptr [ %13, %8 ], [ %7, %6 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %15
}

; Function Attrs: nounwind optsize
define internal fastcc i32 @up_enc_int_b32_dec(ptr noundef readonly %0, ptr nocapture noundef %1) unnamed_addr {
  %3 = icmp eq ptr %0, null
  br i1 %3, label %50, label %4

4:                                                ; preds = %2
  %5 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %50, label %7

7:                                                ; preds = %4, %41
  %8 = phi i1 [ %45, %41 ], [ false, %4 ]
  %9 = phi i64 [ %44, %41 ], [ 0, %4 ]
  %10 = phi i32 [ %43, %41 ], [ 0, %4 ]
  %11 = phi i32 [ %42, %41 ], [ 0, %4 ]
  %12 = getelementptr inbounds i8, ptr %0, i64 %9
  %13 = load i8, ptr %12, align 1
  %14 = sext i8 %13 to i32
  switch i8 %13, label %15 [
    i8 61, label %41
    i8 45, label %41
    i8 32, label %41
    i8 13, label %41
    i8 10, label %41
    i8 9, label %41
  ]

15:                                               ; preds = %7
  %16 = add i8 %13, -65
  %17 = icmp ult i8 %16, 26
  br i1 %17, label %18, label %20

18:                                               ; preds = %15
  %19 = add nsw i32 %14, -65
  br label %29

20:                                               ; preds = %15
  %21 = add i8 %13, -97
  %22 = icmp ult i8 %21, 26
  br i1 %22, label %23, label %25

23:                                               ; preds = %20
  %24 = add nsw i32 %14, -97
  br label %29

25:                                               ; preds = %20
  %26 = add i8 %13, -50
  %27 = icmp ult i8 %26, 6
  %28 = add nsw i32 %14, -24
  br i1 %27, label %29, label %47

29:                                               ; preds = %25, %23, %18
  %30 = phi i32 [ %19, %18 ], [ %24, %23 ], [ %28, %25 ]
  %31 = icmp slt i32 %30, 0
  br i1 %31, label %47, label %32

32:                                               ; preds = %29
  %33 = shl i32 %11, 5
  %34 = or i32 %30, %33
  %35 = add nsw i32 %10, 5
  %36 = icmp sgt i32 %10, 2
  br i1 %36, label %37, label %41

37:                                               ; preds = %32
  %38 = add nsw i32 %10, -3
  %39 = lshr i32 %34, %38
  %40 = trunc i32 %39 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %1, i8 noundef signext %40)
  br label %41

41:                                               ; preds = %7, %7, %7, %7, %7, %7, %37, %32
  %42 = phi i32 [ %34, %32 ], [ %34, %37 ], [ %11, %7 ], [ %11, %7 ], [ %11, %7 ], [ %11, %7 ], [ %11, %7 ], [ %11, %7 ]
  %43 = phi i32 [ %35, %32 ], [ %38, %37 ], [ %10, %7 ], [ %10, %7 ], [ %10, %7 ], [ %10, %7 ], [ %10, %7 ], [ %10, %7 ]
  %44 = add nuw i64 %9, 1
  %45 = icmp uge i64 %44, %5
  %46 = icmp eq i64 %44, %5
  br i1 %46, label %47, label %7

47:                                               ; preds = %25, %29, %41
  %48 = phi i1 [ %45, %41 ], [ %8, %29 ], [ %8, %25 ]
  %49 = zext i1 %48 to i32
  br label %50

50:                                               ; preds = %2, %47, %4
  %51 = phi i32 [ 1, %4 ], [ %49, %47 ], [ 1, %2 ]
  ret i32 %51
}

; Function Attrs: nounwind optsize
define internal i64 @up_enc_b32_dec_bytes(ptr noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = call fastcc i32 @up_enc_int_b32_dec(ptr noundef %0, ptr noundef nonnull %2)
  %4 = icmp eq i32 %3, 0
  %5 = load ptr, ptr %2, align 8
  br i1 %4, label %6, label %7

6:                                                ; preds = %1
  tail call void @free(ptr noundef %5)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.4, i32 noundef 0, i32 noundef 0)
  br label %11

7:                                                ; preds = %1
  %8 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %9 = load i64, ptr %8, align 8
  %10 = tail call fastcc i64 @up_serde_int_bytes_from(ptr noundef %5, i64 noundef %9)
  tail call void @free(ptr noundef %5)
  br label %11

11:                                               ; preds = %7, %6
  %12 = phi i64 [ %10, %7 ], [ 0, %6 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %12
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_b58_enc_str(ptr noundef readonly %0) unnamed_addr {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %5, label %3

3:                                                ; preds = %1
  %4 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %5

5:                                                ; preds = %1, %3
  %6 = phi ptr [ @.serde_str, %1 ], [ %0, %3 ]
  %7 = phi i64 [ 0, %1 ], [ %4, %3 ]
  %8 = tail call fastcc ptr @up_enc_int_b58_enc(ptr noundef nonnull %6, i64 noundef %7)
  ret ptr %8
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_enc_int_b58_enc(ptr nocapture noundef readonly %0, i64 noundef %1) unnamed_addr {
  %3 = alloca %serde_UpSerdeSB, align 8
  %4 = icmp eq i64 %1, 0
  br i1 %4, label %13, label %5

5:                                                ; preds = %2, %10
  %6 = phi i64 [ %11, %10 ], [ 0, %2 ]
  %7 = getelementptr inbounds i8, ptr %0, i64 %6
  %8 = load i8, ptr %7, align 1
  %9 = icmp eq i8 %8, 0
  br i1 %9, label %10, label %13

10:                                               ; preds = %5
  %11 = add nuw i64 %6, 1
  %12 = icmp eq i64 %11, %1
  br i1 %12, label %13, label %5

13:                                               ; preds = %5, %10, %2
  %14 = phi i64 [ 0, %2 ], [ %1, %10 ], [ %6, %5 ]
  %15 = sub i64 %1, %14
  %16 = mul i64 %15, 138
  %17 = udiv i64 %16, 100
  %18 = add nuw nsw i64 %17, 2
  %19 = tail call noalias ptr @calloc(i64 noundef 1, i64 noundef %18)
  %20 = icmp eq ptr %19, null
  br i1 %20, label %25, label %21

21:                                               ; preds = %13
  %22 = icmp ult i64 %14, %1
  br i1 %22, label %23, label %27

23:                                               ; preds = %21
  %24 = getelementptr i8, ptr %19, i64 -1
  br label %31

25:                                               ; preds = %13
  %26 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.serde_str, i64 noundef 0)
  br label %93

27:                                               ; preds = %44, %21
  %28 = phi i64 [ 0, %21 ], [ %45, %44 ]
  %29 = sub i64 %18, %28
  %30 = icmp ult i64 %29, %18
  br i1 %30, label %60, label %68

31:                                               ; preds = %23, %44
  %32 = phi i64 [ %14, %23 ], [ %46, %44 ]
  %33 = phi i64 [ 0, %23 ], [ %45, %44 ]
  %34 = getelementptr inbounds i8, ptr %0, i64 %32
  %35 = load i8, ptr %34, align 1
  %36 = zext i8 %35 to i32
  br label %37

37:                                               ; preds = %31, %48
  %38 = phi i64 [ %18, %31 ], [ %57, %48 ]
  %39 = phi i64 [ 0, %31 ], [ %58, %48 ]
  %40 = phi i32 [ %36, %31 ], [ %56, %48 ]
  %41 = icmp ne i32 %40, 0
  %42 = icmp ult i64 %39, %33
  %43 = select i1 %41, i1 true, i1 %42
  br i1 %43, label %48, label %44

44:                                               ; preds = %48, %37
  %45 = phi i64 [ %18, %48 ], [ %39, %37 ]
  %46 = add nuw i64 %32, 1
  %47 = icmp eq i64 %46, %1
  br i1 %47, label %27, label %31

48:                                               ; preds = %37
  %49 = getelementptr i8, ptr %24, i64 %38
  %50 = load i8, ptr %49, align 1
  %51 = zext i8 %50 to i32
  %52 = shl nuw nsw i32 %51, 8
  %53 = add nsw i32 %52, %40
  %54 = srem i32 %53, 58
  %55 = trunc i32 %54 to i8
  store i8 %55, ptr %49, align 1
  %56 = sdiv i32 %53, 58
  %57 = add nsw i64 %38, -1
  %58 = add nuw nsw i64 %39, 1
  %59 = icmp eq i64 %57, 0
  br i1 %59, label %44, label %37

60:                                               ; preds = %27, %65
  %61 = phi i64 [ %66, %65 ], [ %29, %27 ]
  %62 = getelementptr inbounds i8, ptr %19, i64 %61
  %63 = load i8, ptr %62, align 1
  %64 = icmp eq i8 %63, 0
  br i1 %64, label %65, label %68

65:                                               ; preds = %60
  %66 = add nsw i64 %61, 1
  %67 = icmp eq i64 %66, %18
  br i1 %67, label %68, label %60

68:                                               ; preds = %60, %65, %27
  %69 = phi i64 [ %29, %27 ], [ %18, %65 ], [ %61, %60 ]
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %70 = icmp eq i64 %14, 0
  br i1 %70, label %71, label %73

71:                                               ; preds = %73, %68
  %72 = icmp ult i64 %69, %18
  br i1 %72, label %77, label %86

73:                                               ; preds = %68, %73
  %74 = phi i64 [ %75, %73 ], [ 0, %68 ]
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext 49)
  %75 = add nuw i64 %74, 1
  %76 = icmp eq i64 %75, %14
  br i1 %76, label %71, label %73

77:                                               ; preds = %71, %77
  %78 = phi i64 [ %79, %77 ], [ %69, %71 ]
  %79 = add nsw i64 %78, 1
  %80 = getelementptr inbounds i8, ptr %19, i64 %78
  %81 = load i8, ptr %80, align 1
  %82 = zext i8 %81 to i64
  %83 = getelementptr inbounds i8, ptr @.serde_str.36, i64 %82
  %84 = load i8, ptr %83, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext %84)
  %85 = icmp eq i64 %79, %18
  br i1 %85, label %86, label %77

86:                                               ; preds = %77, %71
  tail call void @free(ptr noundef %19)
  %87 = load ptr, ptr %3, align 8
  %88 = icmp eq ptr %87, null
  %89 = select i1 %88, ptr @.serde_str, ptr %87
  %90 = getelementptr inbounds %serde_UpSerdeSB, ptr %3, i64 0, i32 1
  %91 = load i64, ptr %90, align 8
  %92 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %89, i64 noundef %91)
  tail call void @free(ptr noundef %87)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  br label %93

93:                                               ; preds = %86, %25
  %94 = phi ptr [ %92, %86 ], [ %26, %25 ]
  ret ptr %94
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_b58_enc_bytes(i64 noundef %0) unnamed_addr {
  %2 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %serde_UpSerdeBytes, ptr %2, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = tail call fastcc ptr @up_enc_int_b58_enc(ptr noundef %3, i64 noundef %5)
  ret ptr %6
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_b58_dec_str(ptr noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = call fastcc i32 @up_enc_int_b58_dec(ptr noundef %0, ptr noundef nonnull %2)
  %4 = icmp eq i32 %3, 0
  %5 = load ptr, ptr %2, align 8
  br i1 %4, label %6, label %8

6:                                                ; preds = %1
  tail call void @free(ptr noundef %5)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.5, i32 noundef 0, i32 noundef 0)
  %7 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.serde_str, i64 noundef 0)
  br label %14

8:                                                ; preds = %1
  %9 = icmp eq ptr %5, null
  %10 = select i1 %9, ptr @.serde_str, ptr %5
  %11 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %12 = load i64, ptr %11, align 8
  %13 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %10, i64 noundef %12)
  tail call void @free(ptr noundef %5)
  br label %14

14:                                               ; preds = %8, %6
  %15 = phi ptr [ %13, %8 ], [ %7, %6 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %15
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_enc_int_b58_dec(ptr noundef readonly %0, ptr nocapture noundef %1) unnamed_addr {
  %3 = icmp eq ptr %0, null
  br i1 %3, label %15, label %4

4:                                                ; preds = %2
  %5 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %15, label %7

7:                                                ; preds = %4, %12
  %8 = phi i64 [ %13, %12 ], [ 0, %4 ]
  %9 = getelementptr inbounds i8, ptr %0, i64 %8
  %10 = load i8, ptr %9, align 1
  %11 = icmp eq i8 %10, 49
  br i1 %11, label %12, label %15

12:                                               ; preds = %7
  %13 = add nuw i64 %8, 1
  %14 = icmp eq i64 %13, %5
  br i1 %14, label %15, label %7

15:                                               ; preds = %7, %12, %2, %4
  %16 = phi i64 [ 0, %4 ], [ 0, %2 ], [ %5, %12 ], [ %5, %7 ]
  %17 = phi i64 [ 0, %4 ], [ 0, %2 ], [ %8, %7 ], [ %5, %12 ]
  %18 = sub i64 %16, %17
  %19 = mul i64 %18, 733
  %20 = udiv i64 %19, 1000
  %21 = add nuw nsw i64 %20, 2
  %22 = tail call noalias ptr @calloc(i64 noundef 1, i64 noundef %21)
  %23 = icmp eq ptr %22, null
  br i1 %23, label %94, label %24

24:                                               ; preds = %15
  %25 = icmp ult i64 %17, %16
  br i1 %25, label %26, label %65

26:                                               ; preds = %24
  %27 = getelementptr i8, ptr %22, i64 -1
  br label %28

28:                                               ; preds = %26, %61
  %29 = phi i64 [ %17, %26 ], [ %63, %61 ]
  %30 = phi i64 [ 0, %26 ], [ %62, %61 ]
  %31 = getelementptr inbounds i8, ptr %0, i64 %29
  %32 = load i8, ptr %31, align 1
  br label %33

33:                                               ; preds = %28, %40
  %34 = phi i64 [ 0, %28 ], [ %41, %40 ]
  %35 = getelementptr inbounds i8, ptr @.serde_str.36, i64 %34
  %36 = load i8, ptr %35, align 1
  %37 = icmp eq i8 %36, %32
  br i1 %37, label %38, label %40

38:                                               ; preds = %33
  %39 = trunc i64 %34 to i32
  br label %43

40:                                               ; preds = %33
  %41 = add nuw nsw i64 %34, 1
  %42 = icmp eq i64 %41, 58
  br i1 %42, label %92, label %33

43:                                               ; preds = %38, %50
  %44 = phi i64 [ %58, %50 ], [ %21, %38 ]
  %45 = phi i64 [ %59, %50 ], [ 0, %38 ]
  %46 = phi i32 [ %57, %50 ], [ %39, %38 ]
  %47 = icmp ne i32 %46, 0
  %48 = icmp ult i64 %45, %30
  %49 = select i1 %47, i1 true, i1 %48
  br i1 %49, label %50, label %61

50:                                               ; preds = %43
  %51 = getelementptr i8, ptr %27, i64 %44
  %52 = load i8, ptr %51, align 1
  %53 = zext i8 %52 to i32
  %54 = mul nuw nsw i32 %53, 58
  %55 = add nsw i32 %54, %46
  %56 = trunc i32 %55 to i8
  store i8 %56, ptr %51, align 1
  %57 = ashr i32 %55, 8
  %58 = add nsw i64 %44, -1
  %59 = add nuw nsw i64 %45, 1
  %60 = icmp eq i64 %58, 0
  br i1 %60, label %61, label %43

61:                                               ; preds = %50, %43
  %62 = phi i64 [ %21, %50 ], [ %45, %43 ]
  %63 = add nuw i64 %29, 1
  %64 = icmp eq i64 %63, %16
  br i1 %64, label %65, label %28

65:                                               ; preds = %61, %24
  %66 = phi i64 [ 0, %24 ], [ %62, %61 ]
  %67 = sub i64 %21, %66
  %68 = icmp ult i64 %67, %21
  br i1 %68, label %69, label %77

69:                                               ; preds = %65, %74
  %70 = phi i64 [ %75, %74 ], [ %67, %65 ]
  %71 = getelementptr inbounds i8, ptr %22, i64 %70
  %72 = load i8, ptr %71, align 1
  %73 = icmp eq i8 %72, 0
  br i1 %73, label %74, label %77

74:                                               ; preds = %69
  %75 = add nsw i64 %70, 1
  %76 = icmp eq i64 %75, %21
  br i1 %76, label %77, label %69

77:                                               ; preds = %69, %74, %65
  %78 = phi i64 [ %67, %65 ], [ %21, %74 ], [ %70, %69 ]
  %79 = icmp eq i64 %17, 0
  br i1 %79, label %80, label %82

80:                                               ; preds = %82, %77
  %81 = icmp ult i64 %78, %21
  br i1 %81, label %86, label %92

82:                                               ; preds = %77, %82
  %83 = phi i64 [ %84, %82 ], [ 0, %77 ]
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %1, i8 noundef signext 0)
  %84 = add nuw i64 %83, 1
  %85 = icmp eq i64 %84, %17
  br i1 %85, label %80, label %82

86:                                               ; preds = %80, %86
  %87 = phi i64 [ %88, %86 ], [ %78, %80 ]
  %88 = add nsw i64 %87, 1
  %89 = getelementptr inbounds i8, ptr %22, i64 %87
  %90 = load i8, ptr %89, align 1
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %1, i8 noundef signext %90)
  %91 = icmp eq i64 %88, %21
  br i1 %91, label %92, label %86

92:                                               ; preds = %40, %86, %80
  %93 = phi i32 [ 1, %80 ], [ 1, %86 ], [ 0, %40 ]
  tail call void @free(ptr noundef %22)
  br label %94

94:                                               ; preds = %92, %15
  %95 = phi i32 [ 0, %15 ], [ %93, %92 ]
  ret i32 %95
}

; Function Attrs: nounwind optsize
define internal i64 @up_enc_b58_dec_bytes(ptr noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = call fastcc i32 @up_enc_int_b58_dec(ptr noundef %0, ptr noundef nonnull %2)
  %4 = icmp eq i32 %3, 0
  %5 = load ptr, ptr %2, align 8
  br i1 %4, label %6, label %7

6:                                                ; preds = %1
  tail call void @free(ptr noundef %5)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.6, i32 noundef 0, i32 noundef 0)
  br label %11

7:                                                ; preds = %1
  %8 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %9 = load i64, ptr %8, align 8
  %10 = tail call fastcc i64 @up_serde_int_bytes_from(ptr noundef %5, i64 noundef %9)
  tail call void @free(ptr noundef %5)
  br label %11

11:                                               ; preds = %7, %6
  %12 = phi i64 [ %10, %7 ], [ 0, %6 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %12
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_hex_enc_str(ptr noundef readonly %0) unnamed_addr {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %5, label %3

3:                                                ; preds = %1
  %4 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %5

5:                                                ; preds = %1, %3
  %6 = phi ptr [ @.serde_str, %1 ], [ %0, %3 ]
  %7 = phi i64 [ 0, %1 ], [ %4, %3 ]
  %8 = tail call fastcc ptr @up_enc_int_hex_enc(ptr noundef nonnull %6, i64 noundef %7)
  ret ptr %8
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_enc_int_hex_enc(ptr nocapture noundef readonly %0, i64 noundef %1) unnamed_addr {
  %3 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %4 = shl i64 %1, 1
  %5 = or disjoint i64 %4, 1
  %6 = call fastcc i32 @up_serde_int_sb_res(ptr noundef nonnull %3, i64 noundef %5)
  %7 = icmp eq i64 %1, 0
  br i1 %7, label %8, label %15

8:                                                ; preds = %15, %2
  %9 = load ptr, ptr %3, align 8
  %10 = icmp eq ptr %9, null
  %11 = select i1 %10, ptr @.serde_str, ptr %9
  %12 = getelementptr inbounds %serde_UpSerdeSB, ptr %3, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %11, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  ret ptr %14

15:                                               ; preds = %2, %15
  %16 = phi i64 [ %28, %15 ], [ 0, %2 ]
  %17 = getelementptr inbounds i8, ptr %0, i64 %16
  %18 = load i8, ptr %17, align 1
  %19 = lshr i8 %18, 4
  %20 = zext nneg i8 %19 to i64
  %21 = getelementptr inbounds i8, ptr @.serde_str.37, i64 %20
  %22 = load i8, ptr %21, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext %22)
  %23 = load i8, ptr %17, align 1
  %24 = and i8 %23, 15
  %25 = zext nneg i8 %24 to i64
  %26 = getelementptr inbounds i8, ptr @.serde_str.37, i64 %25
  %27 = load i8, ptr %26, align 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext %27)
  %28 = add nuw i64 %16, 1
  %29 = icmp eq i64 %28, %1
  br i1 %29, label %8, label %15
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_hex_enc_bytes(i64 noundef %0) unnamed_addr {
  %2 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %serde_UpSerdeBytes, ptr %2, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = tail call fastcc ptr @up_enc_int_hex_enc(ptr noundef %3, i64 noundef %5)
  ret ptr %6
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_hex_dec_str(ptr noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = call fastcc i32 @up_enc_int_hex_dec(ptr noundef %0, ptr noundef nonnull %2)
  %4 = icmp eq i32 %3, 0
  %5 = load ptr, ptr %2, align 8
  br i1 %4, label %6, label %8

6:                                                ; preds = %1
  tail call void @free(ptr noundef %5)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.7, i32 noundef 0, i32 noundef 0)
  %7 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.serde_str, i64 noundef 0)
  br label %14

8:                                                ; preds = %1
  %9 = icmp eq ptr %5, null
  %10 = select i1 %9, ptr @.serde_str, ptr %5
  %11 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %12 = load i64, ptr %11, align 8
  %13 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %10, i64 noundef %12)
  tail call void @free(ptr noundef %5)
  br label %14

14:                                               ; preds = %8, %6
  %15 = phi ptr [ %13, %8 ], [ %7, %6 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %15
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_enc_int_hex_dec(ptr noundef readonly %0, ptr nocapture noundef %1) unnamed_addr {
  %3 = icmp eq ptr %0, null
  br i1 %3, label %62, label %4

4:                                                ; preds = %2
  %5 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  %6 = and i64 %5, 1
  %7 = icmp eq i64 %6, 0
  br i1 %7, label %8, label %62

8:                                                ; preds = %4
  %9 = icmp eq i64 %5, 0
  br i1 %9, label %62, label %10

10:                                               ; preds = %8, %54
  %11 = phi i64 [ %58, %54 ], [ 0, %8 ]
  %12 = getelementptr inbounds i8, ptr %0, i64 %11
  %13 = load i8, ptr %12, align 1
  %14 = sext i8 %13 to i32
  %15 = add i8 %13, -48
  %16 = icmp ult i8 %15, 10
  br i1 %16, label %17, label %19

17:                                               ; preds = %10
  %18 = add nsw i32 %14, -48
  br label %29

19:                                               ; preds = %10
  %20 = add i8 %13, -97
  %21 = icmp ult i8 %20, 6
  br i1 %21, label %22, label %24

22:                                               ; preds = %19
  %23 = add nsw i32 %14, -87
  br label %29

24:                                               ; preds = %19
  %25 = add i8 %13, -65
  %26 = icmp ult i8 %25, 6
  %27 = add nsw i32 %14, -55
  %28 = select i1 %26, i32 %27, i32 -1
  br label %29

29:                                               ; preds = %17, %22, %24
  %30 = phi i32 [ %18, %17 ], [ %23, %22 ], [ %28, %24 ]
  %31 = or disjoint i64 %11, 1
  %32 = getelementptr inbounds i8, ptr %0, i64 %31
  %33 = load i8, ptr %32, align 1
  %34 = sext i8 %33 to i32
  %35 = add i8 %33, -48
  %36 = icmp ult i8 %35, 10
  br i1 %36, label %37, label %39

37:                                               ; preds = %29
  %38 = add nsw i32 %34, -48
  br label %49

39:                                               ; preds = %29
  %40 = add i8 %33, -97
  %41 = icmp ult i8 %40, 6
  br i1 %41, label %42, label %44

42:                                               ; preds = %39
  %43 = add nsw i32 %34, -87
  br label %49

44:                                               ; preds = %39
  %45 = add i8 %33, -65
  %46 = icmp ult i8 %45, 6
  %47 = add nsw i32 %34, -55
  %48 = select i1 %46, i32 %47, i32 -1
  br label %49

49:                                               ; preds = %37, %42, %44
  %50 = phi i32 [ %38, %37 ], [ %43, %42 ], [ %48, %44 ]
  %51 = icmp sgt i32 %30, -1
  %52 = icmp sgt i32 %50, -1
  %53 = select i1 %51, i1 %52, i1 false
  br i1 %53, label %54, label %60

54:                                               ; preds = %49
  %55 = shl nuw nsw i32 %30, 4
  %56 = or i32 %50, %55
  %57 = trunc i32 %56 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %1, i8 noundef signext %57)
  %58 = add i64 %11, 2
  %59 = icmp ult i64 %58, %5
  br i1 %59, label %10, label %60

60:                                               ; preds = %49, %54
  %61 = zext i1 %53 to i32
  br label %62

62:                                               ; preds = %2, %8, %60, %4
  %63 = phi i32 [ 0, %4 ], [ 1, %8 ], [ %61, %60 ], [ 1, %2 ]
  ret i32 %63
}

; Function Attrs: nounwind optsize
define internal i64 @up_enc_hex_dec_bytes(ptr noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = call fastcc i32 @up_enc_int_hex_dec(ptr noundef %0, ptr noundef nonnull %2)
  %4 = icmp eq i32 %3, 0
  %5 = load ptr, ptr %2, align 8
  br i1 %4, label %6, label %7

6:                                                ; preds = %1
  tail call void @free(ptr noundef %5)
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.8, i32 noundef 0, i32 noundef 0)
  br label %11

7:                                                ; preds = %1
  %8 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %9 = load i64, ptr %8, align 8
  %10 = tail call fastcc i64 @up_serde_int_bytes_from(ptr noundef %5, i64 noundef %9)
  tail call void @free(ptr noundef %5)
  br label %11

11:                                               ; preds = %7, %6
  %12 = phi i64 [ %10, %7 ], [ 0, %6 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %12
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_url_enc(ptr noundef readonly %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = icmp eq ptr %0, null
  br i1 %3, label %6, label %4

4:                                                ; preds = %1
  %5 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %6

6:                                                ; preds = %1, %4
  %7 = phi ptr [ @.serde_str, %1 ], [ %0, %4 ]
  %8 = phi i64 [ 0, %1 ], [ %5, %4 ]
  call fastcc void @up_enc_int_url_enc_sb(ptr noundef nonnull %2, ptr noundef nonnull %7, i64 noundef %8)
  %9 = load ptr, ptr %2, align 8
  %10 = icmp eq ptr %9, null
  %11 = select i1 %10, ptr @.serde_str, ptr %9
  %12 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %11, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %14
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_enc_int_url_enc_sb(ptr nocapture noundef %0, ptr nocapture noundef readonly %1, i64 noundef %2) unnamed_addr {
  %4 = icmp eq i64 %2, 0
  br i1 %4, label %5, label %6

5:                                                ; preds = %28, %3
  ret void

6:                                                ; preds = %3, %28
  %7 = phi i64 [ %30, %28 ], [ 0, %3 ]
  %8 = getelementptr inbounds i8, ptr %1, i64 %7
  %9 = load i8, ptr %8, align 1
  %10 = freeze i8 %9
  %11 = zext i8 %10 to i32
  %12 = and i8 %10, -33
  %13 = add i8 %12, -65
  %14 = icmp ult i8 %13, 26
  %15 = add i8 %10, -48
  %16 = icmp ult i8 %15, 10
  %17 = or i1 %16, %14
  br i1 %17, label %28, label %18

18:                                               ; preds = %6
  switch i8 %10, label %19 [
    i8 126, label %28
    i8 95, label %28
    i8 46, label %28
    i8 45, label %28
  ]

19:                                               ; preds = %18
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 37)
  %20 = lshr i32 %11, 4
  %21 = zext nneg i32 %20 to i64
  %22 = getelementptr inbounds i8, ptr @.serde_str.38, i64 %21
  %23 = load i8, ptr %22, align 1
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %23)
  %24 = and i32 %11, 15
  %25 = zext nneg i32 %24 to i64
  %26 = getelementptr inbounds i8, ptr @.serde_str.38, i64 %25
  %27 = load i8, ptr %26, align 1
  br label %28

28:                                               ; preds = %6, %18, %18, %18, %18, %19
  %29 = phi i8 [ %27, %19 ], [ %10, %18 ], [ %10, %18 ], [ %10, %18 ], [ %10, %18 ], [ %10, %6 ]
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %29)
  %30 = add nuw i64 %7, 1
  %31 = icmp eq i64 %30, %2
  br i1 %31, label %5, label %6
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_url_dec(ptr noundef readonly %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = icmp eq ptr %0, null
  br i1 %3, label %6, label %4

4:                                                ; preds = %1
  %5 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %6

6:                                                ; preds = %1, %4
  %7 = phi ptr [ @.serde_str, %1 ], [ %0, %4 ]
  %8 = phi i64 [ 0, %1 ], [ %5, %4 ]
  call fastcc void @up_enc_int_url_dec_sb(ptr noundef nonnull %2, ptr noundef nonnull %7, i64 noundef %8)
  %9 = load ptr, ptr %2, align 8
  %10 = icmp eq ptr %9, null
  %11 = select i1 %10, ptr @.serde_str, ptr %9
  %12 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %11, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %14
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_enc_int_url_dec_sb(ptr nocapture noundef %0, ptr nocapture noundef readonly %1, i64 noundef %2) unnamed_addr {
  %4 = icmp eq i64 %2, 0
  br i1 %4, label %5, label %6

5:                                                ; preds = %60, %3
  ret void

6:                                                ; preds = %3, %60
  %7 = phi i64 [ %63, %60 ], [ 0, %3 ]
  %8 = getelementptr inbounds i8, ptr %1, i64 %7
  %9 = load i8, ptr %8, align 1
  switch i8 %9, label %59 [
    i8 37, label %10
    i8 43, label %60
  ]

10:                                               ; preds = %6
  %11 = add i64 %7, 2
  %12 = icmp ult i64 %11, %2
  br i1 %12, label %13, label %59

13:                                               ; preds = %10
  %14 = getelementptr i8, ptr %8, i64 1
  %15 = load i8, ptr %14, align 1
  %16 = sext i8 %15 to i32
  %17 = add i8 %15, -48
  %18 = icmp ult i8 %17, 10
  br i1 %18, label %19, label %21

19:                                               ; preds = %13
  %20 = add nsw i32 %16, -48
  br label %31

21:                                               ; preds = %13
  %22 = add i8 %15, -97
  %23 = icmp ult i8 %22, 6
  br i1 %23, label %24, label %26

24:                                               ; preds = %21
  %25 = add nsw i32 %16, -87
  br label %31

26:                                               ; preds = %21
  %27 = add i8 %15, -65
  %28 = icmp ult i8 %27, 6
  %29 = add nsw i32 %16, -55
  %30 = select i1 %28, i32 %29, i32 -1
  br label %31

31:                                               ; preds = %19, %24, %26
  %32 = phi i32 [ %20, %19 ], [ %25, %24 ], [ %30, %26 ]
  %33 = getelementptr inbounds i8, ptr %1, i64 %11
  %34 = load i8, ptr %33, align 1
  %35 = sext i8 %34 to i32
  %36 = add i8 %34, -48
  %37 = icmp ult i8 %36, 10
  br i1 %37, label %38, label %40

38:                                               ; preds = %31
  %39 = add nsw i32 %35, -48
  br label %50

40:                                               ; preds = %31
  %41 = add i8 %34, -97
  %42 = icmp ult i8 %41, 6
  br i1 %42, label %43, label %45

43:                                               ; preds = %40
  %44 = add nsw i32 %35, -87
  br label %50

45:                                               ; preds = %40
  %46 = add i8 %34, -65
  %47 = icmp ult i8 %46, 6
  %48 = add nsw i32 %35, -55
  %49 = select i1 %47, i32 %48, i32 -1
  br label %50

50:                                               ; preds = %38, %43, %45
  %51 = phi i32 [ %39, %38 ], [ %44, %43 ], [ %49, %45 ]
  %52 = icmp sgt i32 %32, -1
  %53 = icmp sgt i32 %51, -1
  %54 = select i1 %52, i1 %53, i1 false
  br i1 %54, label %55, label %59

55:                                               ; preds = %50
  %56 = shl nuw nsw i32 %32, 4
  %57 = or i32 %51, %56
  %58 = trunc i32 %57 to i8
  br label %60

59:                                               ; preds = %6, %50, %10
  br label %60

60:                                               ; preds = %6, %55, %59
  %61 = phi i8 [ %58, %55 ], [ %9, %59 ], [ 32, %6 ]
  %62 = phi i64 [ %11, %55 ], [ %7, %59 ], [ %7, %6 ]
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %61)
  %63 = add nuw i64 %62, 1
  %64 = icmp ult i64 %63, %2
  br i1 %64, label %6, label %5
}

; Function Attrs: nounwind optsize
define internal i64 @up_enc_query_parse(ptr noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = alloca %serde_UpSerdeSB, align 8
  %4 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %5 = icmp eq ptr %0, null
  br i1 %5, label %65, label %6

6:                                                ; preds = %1
  %7 = load i8, ptr %0, align 1
  %8 = icmp eq i8 %7, 63
  %9 = zext i1 %8 to i64
  %10 = getelementptr inbounds i8, ptr %0, i64 %9
  %11 = load i8, ptr %10, align 1
  %12 = icmp eq i8 %11, 0
  br i1 %12, label %65, label %13

13:                                               ; preds = %6
  %14 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %15 = getelementptr inbounds %serde_UpSerdeSB, ptr %3, i64 0, i32 1
  br label %16

16:                                               ; preds = %13, %58
  %17 = phi i8 [ %11, %13 ], [ %63, %58 ]
  %18 = phi ptr [ %10, %13 ], [ %62, %58 ]
  br label %19

19:                                               ; preds = %16, %22
  %20 = phi i8 [ %24, %22 ], [ %17, %16 ]
  %21 = phi ptr [ %23, %22 ], [ %18, %16 ]
  switch i8 %20, label %22 [
    i8 0, label %25
    i8 38, label %25
  ]

22:                                               ; preds = %19
  %23 = getelementptr inbounds i8, ptr %21, i64 1
  %24 = load i8, ptr %23, align 1
  br label %19

25:                                               ; preds = %19, %19
  %26 = icmp ult ptr %18, %21
  br i1 %26, label %27, label %43

27:                                               ; preds = %25, %31
  %28 = phi ptr [ %32, %31 ], [ %18, %25 ]
  %29 = load i8, ptr %28, align 1
  %30 = icmp eq i8 %29, 61
  br i1 %30, label %34, label %31

31:                                               ; preds = %27
  %32 = getelementptr inbounds i8, ptr %28, i64 1
  %33 = icmp eq ptr %32, %21
  br i1 %33, label %43, label %27

34:                                               ; preds = %27
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %35 = ptrtoint ptr %28 to i64
  %36 = ptrtoint ptr %18 to i64
  %37 = sub i64 %35, %36
  call fastcc void @up_enc_int_url_dec_sb(ptr noundef nonnull %2, ptr noundef nonnull %18, i64 noundef %37)
  %38 = getelementptr inbounds i8, ptr %28, i64 1
  %39 = ptrtoint ptr %21 to i64
  %40 = ptrtoint ptr %38 to i64
  %41 = sub i64 %39, %40
  call fastcc void @up_enc_int_url_dec_sb(ptr noundef nonnull %3, ptr noundef nonnull %38, i64 noundef %41)
  %42 = load ptr, ptr %3, align 8
  br label %48

43:                                               ; preds = %31, %25
  %44 = phi ptr [ %18, %25 ], [ %21, %31 ]
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %45 = ptrtoint ptr %44 to i64
  %46 = ptrtoint ptr %18 to i64
  %47 = sub i64 %45, %46
  call fastcc void @up_enc_int_url_dec_sb(ptr noundef nonnull %2, ptr noundef nonnull %18, i64 noundef %47)
  br label %48

48:                                               ; preds = %43, %34
  %49 = phi ptr [ null, %43 ], [ %42, %34 ]
  %50 = load i64, ptr %14, align 8
  %51 = icmp eq i64 %50, 0
  %52 = load ptr, ptr %2, align 8
  br i1 %51, label %58, label %53

53:                                               ; preds = %48
  %54 = icmp eq ptr %49, null
  %55 = select i1 %54, ptr @.serde_str, ptr %49
  %56 = load i64, ptr %15, align 8
  %57 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %55, i64 noundef %56)
  tail call void @up_json_obj_set_node(ptr noundef %4, ptr noundef %52, ptr noundef %57)
  br label %58

58:                                               ; preds = %53, %48
  tail call void @free(ptr noundef %52)
  tail call void @free(ptr noundef %49)
  %59 = load i8, ptr %21, align 1
  %60 = icmp ne i8 %59, 0
  %61 = zext i1 %60 to i64
  %62 = getelementptr inbounds i8, ptr %21, i64 %61
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  %63 = load i8, ptr %62, align 1
  %64 = icmp eq i8 %63, 0
  br i1 %64, label %65, label %16

65:                                               ; preds = %58, %6, %1
  %66 = tail call i64 @up_json_wrap(ptr noundef %4, i8 noundef signext 1)
  ret i64 %66
}

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_jstr_n(ptr noundef readonly %0, i64 noundef %1) unnamed_addr {
  %3 = tail call ptr @up_json_alloc_node(i8 noundef signext 5)
  %4 = icmp eq ptr %0, null
  %5 = select i1 %4, ptr @.serde_str, ptr %0
  %6 = add i64 %1, 1
  %7 = tail call noalias ptr @malloc(i64 noundef %6)
  %8 = icmp eq ptr %7, null
  br i1 %8, label %14, label %9

9:                                                ; preds = %2
  %10 = icmp eq i64 %1, 0
  br i1 %10, label %12, label %11

11:                                               ; preds = %9
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %7, ptr nonnull align 1 %5, i64 %1, i1 false)
  br label %12

12:                                               ; preds = %11, %9
  %13 = getelementptr inbounds i8, ptr %7, i64 %1
  store i8 0, ptr %13, align 1
  br label %14

14:                                               ; preds = %2, %12
  %15 = getelementptr inbounds %serde_UpSerdeJNode, ptr %3, i64 0, i32 4
  store ptr %7, ptr %15, align 8
  ret ptr %3
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_query_stringify(i64 noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = alloca [32 x i8], align 16
  %4 = alloca [64 x i8], align 16
  %5 = tail call ptr @up_json_node_of(i64 noundef %0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %6 = icmp eq ptr %5, null
  br i1 %6, label %60, label %7

7:                                                ; preds = %1
  %8 = load i8, ptr %5, align 8
  %9 = icmp eq i8 %8, 7
  br i1 %9, label %10, label %60

10:                                               ; preds = %7
  %11 = getelementptr inbounds %serde_UpSerdeJNode, ptr %5, i64 0, i32 7
  %12 = load i64, ptr %11, align 8
  %13 = icmp sgt i64 %12, 0
  br i1 %13, label %14, label %60

14:                                               ; preds = %10
  %15 = getelementptr inbounds %serde_UpSerdeJNode, ptr %5, i64 0, i32 5
  %16 = getelementptr inbounds %serde_UpSerdeJNode, ptr %5, i64 0, i32 6
  br label %17

17:                                               ; preds = %14, %52
  %18 = phi i64 [ 0, %14 ], [ %53, %52 ]
  %19 = icmp eq i64 %18, 0
  br i1 %19, label %21, label %20

20:                                               ; preds = %17
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 38)
  br label %21

21:                                               ; preds = %20, %17
  %22 = load ptr, ptr %15, align 8
  %23 = getelementptr inbounds ptr, ptr %22, i64 %18
  %24 = load ptr, ptr %23, align 8
  %25 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %24)
  call fastcc void @up_enc_int_url_enc_sb(ptr noundef nonnull %2, ptr noundef %24, i64 noundef %25)
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 61)
  %26 = load ptr, ptr %16, align 8
  %27 = getelementptr inbounds ptr, ptr %26, i64 %18
  %28 = load ptr, ptr %27, align 8
  %29 = load i8, ptr %28, align 8
  switch i8 %29, label %52 [
    i8 5, label %30
    i8 3, label %36
    i8 4, label %41
    i8 2, label %46
  ]

30:                                               ; preds = %21
  %31 = getelementptr inbounds %serde_UpSerdeJNode, ptr %28, i64 0, i32 4
  %32 = load ptr, ptr %31, align 8
  %33 = icmp eq ptr %32, null
  br i1 %33, label %52, label %34

34:                                               ; preds = %30
  %35 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %32)
  call fastcc void @up_enc_int_url_enc_sb(ptr noundef nonnull %2, ptr noundef nonnull %32, i64 noundef %35)
  br label %52

36:                                               ; preds = %21
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %3)
  %37 = getelementptr inbounds %serde_UpSerdeJNode, ptr %28, i64 0, i32 2
  %38 = load i64, ptr %37, align 8
  %39 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %3, i64 noundef 32, ptr noundef nonnull @.serde_str.9, i64 noundef %38)
  %40 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %3)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %2, ptr noundef nonnull %3, i64 noundef %40)
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %3)
  br label %52

41:                                               ; preds = %21
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull %4)
  %42 = getelementptr inbounds %serde_UpSerdeJNode, ptr %28, i64 0, i32 3
  %43 = load double, ptr %42, align 8
  %44 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %4, i64 noundef 64, ptr noundef nonnull @.serde_str.10, double noundef %43)
  %45 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %4)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %2, ptr noundef nonnull %4, i64 noundef %45)
  call void @llvm.lifetime.end.p0(i64 64, ptr nonnull %4)
  br label %52

46:                                               ; preds = %21
  %47 = getelementptr inbounds %serde_UpSerdeJNode, ptr %28, i64 0, i32 1
  %48 = load i8, ptr %47, align 1
  %49 = icmp eq i8 %48, 0
  %50 = select i1 %49, ptr @.serde_str.12, ptr @.serde_str.11
  %51 = select i1 %49, i64 5, i64 4
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %2, ptr noundef nonnull %50, i64 noundef %51)
  br label %52

52:                                               ; preds = %21, %30, %36, %46, %41, %34
  %53 = add nuw nsw i64 %18, 1
  %54 = load i64, ptr %11, align 8
  %55 = icmp slt i64 %53, %54
  br i1 %55, label %17, label %56

56:                                               ; preds = %52
  %57 = load ptr, ptr %2, align 8
  %58 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %59 = load i64, ptr %58, align 8
  br label %60

60:                                               ; preds = %56, %10, %7, %1
  %61 = phi i64 [ %59, %56 ], [ 0, %10 ], [ 0, %7 ], [ 0, %1 ]
  %62 = phi ptr [ %57, %56 ], [ null, %10 ], [ null, %7 ], [ null, %1 ]
  %63 = icmp eq ptr %62, null
  %64 = select i1 %63, ptr @.serde_str, ptr %62
  %65 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %64, i64 noundef %61)
  tail call void @free(ptr noundef %62)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %65
}

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_sb_ch(ptr nocapture noundef %0, i8 noundef signext %1) unnamed_addr {
  %3 = tail call fastcc i32 @up_serde_int_sb_res(ptr noundef %0, i64 noundef 1)
  %4 = icmp eq i32 %3, 0
  br i1 %4, label %14, label %5

5:                                                ; preds = %2
  %6 = load ptr, ptr %0, align 8
  %7 = getelementptr inbounds %serde_UpSerdeSB, ptr %0, i64 0, i32 1
  %8 = load i64, ptr %7, align 8
  %9 = add i64 %8, 1
  store i64 %9, ptr %7, align 8
  %10 = getelementptr inbounds i8, ptr %6, i64 %8
  store i8 %1, ptr %10, align 1
  %11 = load ptr, ptr %0, align 8
  %12 = load i64, ptr %7, align 8
  %13 = getelementptr inbounds i8, ptr %11, i64 %12
  store i8 0, ptr %13, align 1
  br label %14

14:                                               ; preds = %5, %2
  ret void
}

; Function Attrs: nofree nounwind optsize

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_sb_str(ptr nocapture noundef %0, ptr noundef readonly %1) unnamed_addr {
  %3 = icmp eq ptr %1, null
  br i1 %3, label %6, label %4

4:                                                ; preds = %2
  %5 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %1)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %1, i64 noundef %5)
  br label %6

6:                                                ; preds = %4, %2
  ret void
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_html_escape(ptr noundef readonly %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = icmp eq ptr %0, null
  br i1 %3, label %11, label %4

4:                                                ; preds = %1
  %5 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %11, label %17

7:                                                ; preds = %27
  %8 = load ptr, ptr %2, align 8
  %9 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %10 = load i64, ptr %9, align 8
  br label %11

11:                                               ; preds = %1, %7, %4
  %12 = phi i64 [ %10, %7 ], [ 0, %4 ], [ 0, %1 ]
  %13 = phi ptr [ %8, %7 ], [ null, %4 ], [ null, %1 ]
  %14 = icmp eq ptr %13, null
  %15 = select i1 %14, ptr @.serde_str, ptr %13
  %16 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %15, i64 noundef %12)
  tail call void @free(ptr noundef %13)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %16

17:                                               ; preds = %4, %27
  %18 = phi i64 [ %28, %27 ], [ 0, %4 ]
  %19 = getelementptr inbounds i8, ptr %0, i64 %18
  %20 = load i8, ptr %19, align 1
  switch i8 %20, label %26 [
    i8 38, label %21
    i8 60, label %22
    i8 62, label %23
    i8 34, label %24
    i8 39, label %25
  ]

21:                                               ; preds = %17
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %2, ptr noundef nonnull @.serde_str.13, i64 noundef 5)
  br label %27

22:                                               ; preds = %17
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %2, ptr noundef nonnull @.serde_str.14, i64 noundef 4)
  br label %27

23:                                               ; preds = %17
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %2, ptr noundef nonnull @.serde_str.15, i64 noundef 4)
  br label %27

24:                                               ; preds = %17
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %2, ptr noundef nonnull @.serde_str.16, i64 noundef 6)
  br label %27

25:                                               ; preds = %17
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %2, ptr noundef nonnull @.serde_str.17, i64 noundef 5)
  br label %27

26:                                               ; preds = %17
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %20)
  br label %27

27:                                               ; preds = %22, %24, %26, %25, %23, %21
  %28 = add nuw i64 %18, 1
  %29 = icmp eq i64 %28, %5
  br i1 %29, label %7, label %17
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_html_unescape(ptr noundef readonly %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = icmp eq ptr %0, null
  br i1 %3, label %6, label %4

4:                                                ; preds = %1
  %5 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %6

6:                                                ; preds = %1, %4
  %7 = phi ptr [ @.serde_str, %1 ], [ %0, %4 ]
  %8 = phi i64 [ 0, %1 ], [ %5, %4 ]
  call fastcc void @up_enc_int_html_unesc_sb(ptr noundef nonnull %2, ptr noundef nonnull %7, i64 noundef %8)
  %9 = load ptr, ptr %2, align 8
  %10 = icmp eq ptr %9, null
  %11 = select i1 %10, ptr @.serde_str, ptr %9
  %12 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %11, i64 noundef %13)
  tail call void @free(ptr noundef %9)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %14
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_enc_int_html_unesc_sb(ptr nocapture noundef %0, ptr nocapture noundef readonly %1, i64 noundef %2) unnamed_addr {
  %4 = icmp eq i64 %2, 0
  br i1 %4, label %5, label %6

5:                                                ; preds = %107, %3
  ret void

6:                                                ; preds = %3, %107
  %7 = phi i64 [ %109, %107 ], [ 0, %3 ]
  %8 = getelementptr inbounds i8, ptr %1, i64 %7
  %9 = load i8, ptr %8, align 1
  %10 = icmp eq i8 %9, 38
  br i1 %10, label %11, label %106

11:                                               ; preds = %6
  %12 = add i64 %7, 4
  %13 = icmp ult i64 %12, %2
  br i1 %13, label %14, label %18

14:                                               ; preds = %11
  %15 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(5) %8, ptr noundef nonnull dereferenceable(5) @.serde_str.13, i64 noundef 5)
  %16 = icmp eq i32 %15, 0
  br i1 %16, label %17, label %18

17:                                               ; preds = %14
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 38)
  br label %107

18:                                               ; preds = %14, %11
  %19 = add i64 %7, 3
  %20 = icmp ult i64 %19, %2
  br i1 %20, label %21, label %29

21:                                               ; preds = %18
  %22 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(4) %8, ptr noundef nonnull dereferenceable(4) @.serde_str.14, i64 noundef 4)
  %23 = icmp eq i32 %22, 0
  br i1 %23, label %24, label %25

24:                                               ; preds = %21
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 60)
  br label %107

25:                                               ; preds = %21
  %26 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(4) %8, ptr noundef nonnull dereferenceable(4) @.serde_str.15, i64 noundef 4)
  %27 = icmp eq i32 %26, 0
  br i1 %27, label %28, label %29

28:                                               ; preds = %25
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 62)
  br label %107

29:                                               ; preds = %18, %25
  %30 = add i64 %7, 5
  %31 = icmp ult i64 %30, %2
  br i1 %31, label %32, label %40

32:                                               ; preds = %29
  %33 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(6) %8, ptr noundef nonnull dereferenceable(6) @.serde_str.16, i64 noundef 6)
  %34 = icmp eq i32 %33, 0
  br i1 %34, label %35, label %36

35:                                               ; preds = %32
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 34)
  br label %107

36:                                               ; preds = %32
  %37 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(6) %8, ptr noundef nonnull dereferenceable(6) @.serde_str.39, i64 noundef 6)
  %38 = icmp eq i32 %37, 0
  br i1 %38, label %39, label %40

39:                                               ; preds = %36
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 39)
  br label %107

40:                                               ; preds = %29, %36
  %41 = add i64 %7, 2
  %42 = icmp ult i64 %41, %2
  br i1 %42, label %43, label %106

43:                                               ; preds = %40
  %44 = getelementptr i8, ptr %8, i64 1
  %45 = load i8, ptr %44, align 1
  %46 = icmp eq i8 %45, 35
  br i1 %46, label %47, label %106

47:                                               ; preds = %43
  %48 = getelementptr inbounds i8, ptr %1, i64 %41
  %49 = load i8, ptr %48, align 1
  switch i8 %49, label %50 [
    i8 120, label %55
    i8 88, label %55
  ]

50:                                               ; preds = %47
  %51 = getelementptr inbounds i8, ptr %1, i64 %41
  %52 = load i8, ptr %51, align 1
  %53 = add i8 %52, -48
  %54 = icmp ult i8 %53, 10
  br i1 %54, label %88, label %94

55:                                               ; preds = %47, %47
  br i1 %20, label %56, label %106

56:                                               ; preds = %55, %73
  %57 = phi i32 [ 1, %73 ], [ 0, %55 ]
  %58 = phi i32 [ %78, %73 ], [ 0, %55 ]
  %59 = phi i64 [ %77, %73 ], [ %19, %55 ]
  %60 = getelementptr inbounds i8, ptr %1, i64 %59
  %61 = load i8, ptr %60, align 1
  %62 = sext i8 %61 to i32
  %63 = add i8 %61, -48
  %64 = icmp ult i8 %63, 10
  br i1 %64, label %73, label %65

65:                                               ; preds = %56
  %66 = add i8 %61, -97
  %67 = icmp ult i8 %66, 6
  br i1 %67, label %71, label %68

68:                                               ; preds = %65
  %69 = add i8 %61, -65
  %70 = icmp ult i8 %69, 6
  br i1 %70, label %73, label %94

71:                                               ; preds = %65
  %72 = icmp sgt i8 %61, 86
  br i1 %72, label %73, label %94

73:                                               ; preds = %68, %71, %56
  %74 = phi i32 [ -48, %56 ], [ -87, %71 ], [ -55, %68 ]
  %75 = add nsw i32 %74, %62
  %76 = shl i32 %58, 4
  %77 = add nuw i64 %59, 1
  %78 = add i32 %75, %76
  %79 = icmp ult i64 %77, %2
  br i1 %79, label %56, label %94

80:                                               ; preds = %88
  %81 = mul i32 %91, 10
  %82 = zext nneg i8 %89 to i32
  %83 = add i32 %81, %82
  %84 = getelementptr inbounds i8, ptr %1, i64 %92
  %85 = load i8, ptr %84, align 1
  %86 = add i8 %85, -48
  %87 = icmp ult i8 %86, 10
  br i1 %87, label %88, label %94

88:                                               ; preds = %50, %80
  %89 = phi i8 [ %86, %80 ], [ %53, %50 ]
  %90 = phi i64 [ %92, %80 ], [ %41, %50 ]
  %91 = phi i32 [ %83, %80 ], [ 0, %50 ]
  %92 = add i64 %90, 1
  %93 = icmp eq i64 %92, %2
  br i1 %93, label %106, label %80

94:                                               ; preds = %73, %71, %68, %80, %50
  %95 = phi i64 [ %41, %50 ], [ %92, %80 ], [ %77, %73 ], [ %59, %71 ], [ %59, %68 ]
  %96 = phi i32 [ 0, %50 ], [ %83, %80 ], [ %78, %73 ], [ %58, %71 ], [ %58, %68 ]
  %97 = phi i32 [ 0, %50 ], [ 1, %80 ], [ 1, %73 ], [ %57, %71 ], [ %57, %68 ]
  %98 = icmp ne i32 %97, 0
  %99 = icmp ult i64 %95, %2
  %100 = and i1 %99, %98
  br i1 %100, label %101, label %106

101:                                              ; preds = %94
  %102 = getelementptr inbounds i8, ptr %1, i64 %95
  %103 = load i8, ptr %102, align 1
  %104 = icmp eq i8 %103, 59
  br i1 %104, label %105, label %106

105:                                              ; preds = %101
  tail call fastcc void @up_serde_int_utf8_push(ptr noundef %0, i32 noundef %96)
  br label %107

106:                                              ; preds = %88, %55, %94, %101, %40, %43, %6
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %9)
  br label %107

107:                                              ; preds = %105, %106, %39, %35, %28, %24, %17
  %108 = phi i64 [ %12, %17 ], [ %19, %24 ], [ %19, %28 ], [ %30, %35 ], [ %30, %39 ], [ %95, %105 ], [ %7, %106 ]
  %109 = add i64 %108, 1
  %110 = icmp ult i64 %109, %2
  br i1 %110, label %6, label %5
}

; Function Attrs: nofree nounwind optsize memory(argmem: read)
define internal noundef signext i8 @up_enc_utf8_valid(ptr noundef readonly %0) unnamed_addr {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %91, label %3

3:                                                ; preds = %1
  %4 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  %5 = icmp eq i64 %4, 0
  br i1 %5, label %91, label %6

6:                                                ; preds = %3, %88
  %7 = phi i64 [ %89, %88 ], [ 0, %3 ]
  %8 = getelementptr inbounds i8, ptr %0, i64 %7
  %9 = load i8, ptr %8, align 1
  %10 = zext i8 %9 to i32
  %11 = icmp sgt i8 %9, -1
  br i1 %11, label %12, label %14

12:                                               ; preds = %6
  %13 = add nuw i64 %7, 1
  br label %88

14:                                               ; preds = %6
  %15 = and i32 %10, 224
  %16 = icmp eq i32 %15, 192
  br i1 %16, label %17, label %29

17:                                               ; preds = %14
  %18 = add nuw i64 %7, 1
  %19 = icmp ult i64 %18, %4
  br i1 %19, label %20, label %91

20:                                               ; preds = %17
  %21 = getelementptr inbounds i8, ptr %0, i64 %18
  %22 = load i8, ptr %21, align 1
  %23 = and i8 %22, -64
  %24 = icmp ne i8 %23, -128
  %25 = icmp ult i8 %9, -62
  %26 = or i1 %25, %24
  br i1 %26, label %91, label %27

27:                                               ; preds = %20
  %28 = add nuw i64 %7, 2
  br label %88

29:                                               ; preds = %14
  %30 = and i32 %10, 240
  %31 = icmp eq i32 %30, 224
  br i1 %31, label %32, label %57

32:                                               ; preds = %29
  %33 = add i64 %7, 2
  %34 = icmp ult i64 %33, %4
  br i1 %34, label %35, label %91

35:                                               ; preds = %32
  %36 = getelementptr i8, ptr %8, i64 1
  %37 = load i8, ptr %36, align 1
  %38 = zext i8 %37 to i32
  %39 = and i32 %38, 192
  %40 = icmp eq i32 %39, 128
  br i1 %40, label %41, label %91

41:                                               ; preds = %35
  %42 = getelementptr inbounds i8, ptr %0, i64 %33
  %43 = load i8, ptr %42, align 1
  %44 = and i8 %43, -64
  %45 = icmp eq i8 %44, -128
  br i1 %45, label %46, label %91

46:                                               ; preds = %41
  %47 = shl nuw nsw i32 %10, 12
  %48 = and i32 %47, 61440
  %49 = shl nuw nsw i32 %38, 6
  %50 = and i32 %49, 4032
  %51 = or disjoint i32 %50, %48
  %52 = icmp ugt i32 %51, 2047
  %53 = and i32 %51, 63488
  %54 = icmp ne i32 %53, 55296
  %55 = and i1 %52, %54
  %56 = add i64 %7, 3
  br i1 %55, label %88, label %91

57:                                               ; preds = %29
  %58 = and i32 %10, 248
  %59 = icmp eq i32 %58, 240
  br i1 %59, label %60, label %91

60:                                               ; preds = %57
  %61 = add i64 %7, 3
  %62 = icmp ult i64 %61, %4
  br i1 %62, label %63, label %91

63:                                               ; preds = %60
  %64 = getelementptr i8, ptr %8, i64 1
  %65 = load i8, ptr %64, align 1
  %66 = zext i8 %65 to i32
  %67 = and i32 %66, 192
  %68 = icmp eq i32 %67, 128
  br i1 %68, label %69, label %91

69:                                               ; preds = %63
  %70 = getelementptr i8, ptr %8, i64 2
  %71 = load i8, ptr %70, align 1
  %72 = and i8 %71, -64
  %73 = icmp eq i8 %72, -128
  br i1 %73, label %74, label %91

74:                                               ; preds = %69
  %75 = getelementptr inbounds i8, ptr %0, i64 %61
  %76 = load i8, ptr %75, align 1
  %77 = and i8 %76, -64
  %78 = icmp eq i8 %77, -128
  br i1 %78, label %79, label %91

79:                                               ; preds = %74
  %80 = shl nuw nsw i32 %10, 18
  %81 = and i32 %80, 1835008
  %82 = shl nuw nsw i32 %66, 12
  %83 = and i32 %82, 196608
  %84 = add nsw i32 %81, -65536
  %85 = add nsw i32 %84, %83
  %86 = icmp ult i32 %85, 1048576
  %87 = add i64 %7, 4
  br i1 %86, label %88, label %91

88:                                               ; preds = %12, %46, %79, %27
  %89 = phi i64 [ %13, %12 ], [ %28, %27 ], [ %56, %46 ], [ %87, %79 ]
  %90 = icmp ult i64 %89, %4
  br i1 %90, label %6, label %91

91:                                               ; preds = %88, %46, %79, %20, %17, %41, %35, %32, %74, %69, %63, %60, %57, %3, %1
  %92 = phi i8 [ 1, %1 ], [ 1, %3 ], [ 1, %88 ], [ 0, %46 ], [ 0, %79 ], [ 0, %20 ], [ 0, %17 ], [ 0, %41 ], [ 0, %35 ], [ 0, %32 ], [ 0, %74 ], [ 0, %69 ], [ 0, %63 ], [ 0, %60 ], [ 0, %57 ]
  ret i8 %92
}

; Function Attrs: nofree nounwind optsize memory(argmem: read)
define internal i64 @up_enc_utf8_len(ptr noundef readonly %0) unnamed_addr {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %17, label %3

3:                                                ; preds = %1
  %4 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  %5 = icmp eq i64 %4, 0
  br i1 %5, label %17, label %6

6:                                                ; preds = %3, %6
  %7 = phi i64 [ %15, %6 ], [ 0, %3 ]
  %8 = phi i64 [ %14, %6 ], [ 0, %3 ]
  %9 = getelementptr inbounds i8, ptr %0, i64 %7
  %10 = load i8, ptr %9, align 1
  %11 = and i8 %10, -64
  %12 = icmp ne i8 %11, -128
  %13 = zext i1 %12 to i64
  %14 = add nuw nsw i64 %8, %13
  %15 = add nuw i64 %7, 1
  %16 = icmp eq i64 %15, %4
  br i1 %16, label %17, label %6

17:                                               ; preds = %6, %3, %1
  %18 = phi i64 [ 0, %1 ], [ 0, %3 ], [ %14, %6 ]
  ret i64 %18
}

; Function Attrs: nounwind optsize
define internal i64 @up_enc_utf16le_enc(ptr noundef readonly %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = icmp eq ptr %0, null
  %4 = select i1 %3, ptr @.serde_str, ptr %0
  br i1 %3, label %96, label %5

5:                                                ; preds = %1
  %6 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  %7 = icmp eq i64 %6, 0
  br i1 %7, label %96, label %8

8:                                                ; preds = %5, %88
  %9 = phi i64 [ %90, %88 ], [ 0, %5 ]
  %10 = add nuw i64 %9, 1
  %11 = getelementptr inbounds i8, ptr %4, i64 %9
  %12 = load i8, ptr %11, align 1
  %13 = zext i8 %12 to i32
  %14 = icmp ugt i8 %12, -17
  br i1 %14, label %15, label %18

15:                                               ; preds = %8
  %16 = add i64 %9, 3
  %17 = icmp ult i64 %16, %6
  br i1 %17, label %39, label %20

18:                                               ; preds = %8
  %19 = icmp ugt i8 %12, -33
  br i1 %19, label %20, label %32

20:                                               ; preds = %15, %18
  %21 = add i64 %9, 2
  %22 = icmp ult i64 %21, %6
  br i1 %22, label %23, label %32

23:                                               ; preds = %20
  %24 = shl nuw nsw i32 %13, 12
  %25 = and i32 %24, 61440
  %26 = getelementptr inbounds i8, ptr %4, i64 %10
  %27 = load i8, ptr %26, align 1
  %28 = and i8 %27, 63
  %29 = zext nneg i8 %28 to i32
  %30 = shl nuw nsw i32 %29, 6
  %31 = or disjoint i32 %30, %25
  br label %61

32:                                               ; preds = %20, %18
  %33 = icmp ugt i8 %12, -65
  %34 = icmp ult i64 %10, %6
  %35 = and i1 %34, %33
  br i1 %35, label %36, label %71

36:                                               ; preds = %32
  %37 = shl nuw nsw i32 %13, 6
  %38 = and i32 %37, 1984
  br label %61

39:                                               ; preds = %15
  %40 = shl nuw nsw i32 %13, 18
  %41 = and i32 %40, 1835008
  %42 = getelementptr inbounds i8, ptr %4, i64 %10
  %43 = load i8, ptr %42, align 1
  %44 = and i8 %43, 63
  %45 = zext nneg i8 %44 to i32
  %46 = shl nuw nsw i32 %45, 12
  %47 = or disjoint i32 %46, %41
  %48 = getelementptr i8, ptr %11, i64 2
  %49 = load i8, ptr %48, align 1
  %50 = and i8 %49, 63
  %51 = zext nneg i8 %50 to i32
  %52 = shl nuw nsw i32 %51, 6
  %53 = or disjoint i32 %47, %52
  %54 = getelementptr inbounds i8, ptr %4, i64 %16
  %55 = load i8, ptr %54, align 1
  %56 = and i8 %55, 63
  %57 = zext nneg i8 %56 to i32
  %58 = or disjoint i32 %53, %57
  %59 = add i64 %9, 4
  %60 = icmp ult i32 %58, 65536
  br i1 %60, label %71, label %77

61:                                               ; preds = %23, %36
  %62 = phi i64 [ %10, %36 ], [ %21, %23 ]
  %63 = phi i32 [ %38, %36 ], [ %31, %23 ]
  %64 = phi i64 [ 2, %36 ], [ 3, %23 ]
  %65 = getelementptr inbounds i8, ptr %4, i64 %62
  %66 = load i8, ptr %65, align 1
  %67 = and i8 %66, 63
  %68 = zext nneg i8 %67 to i32
  %69 = or disjoint i32 %63, %68
  %70 = add i64 %9, %64
  br label %71

71:                                               ; preds = %61, %32, %39
  %72 = phi i64 [ %59, %39 ], [ %10, %32 ], [ %70, %61 ]
  %73 = phi i32 [ %58, %39 ], [ %13, %32 ], [ %69, %61 ]
  %74 = trunc i32 %73 to i8
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %74)
  %75 = lshr i32 %73, 8
  %76 = trunc i32 %75 to i8
  br label %88

77:                                               ; preds = %39
  %78 = add nuw nsw i32 %53, 67043328
  %79 = lshr i32 %78, 10
  %80 = add nuw nsw i32 %79, 55296
  %81 = trunc i32 %79 to i8
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %81)
  %82 = lshr i32 %80, 8
  %83 = trunc i32 %82 to i8
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %83)
  %84 = trunc i32 %58 to i8
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %84)
  %85 = lshr i8 %49, 2
  %86 = and i8 %85, 3
  %87 = or disjoint i8 %86, -36
  br label %88

88:                                               ; preds = %77, %71
  %89 = phi i8 [ %87, %77 ], [ %76, %71 ]
  %90 = phi i64 [ %59, %77 ], [ %72, %71 ]
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %89)
  %91 = icmp ult i64 %90, %6
  br i1 %91, label %8, label %92

92:                                               ; preds = %88
  %93 = load ptr, ptr %2, align 8
  %94 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %95 = load i64, ptr %94, align 8
  br label %96

96:                                               ; preds = %1, %92, %5
  %97 = phi i64 [ %95, %92 ], [ 0, %5 ], [ 0, %1 ]
  %98 = phi ptr [ %93, %92 ], [ null, %5 ], [ null, %1 ]
  %99 = tail call fastcc i64 @up_serde_int_bytes_from(ptr noundef %98, i64 noundef %97)
  tail call void @free(ptr noundef %98)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %99
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_utf16le_dec(i64 noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = getelementptr inbounds %serde_UpSerdeBytes, ptr %3, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = icmp sgt i64 %5, 1
  br i1 %6, label %17, label %11

7:                                                ; preds = %51
  %8 = load ptr, ptr %2, align 8
  %9 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %10 = load i64, ptr %9, align 8
  br label %11

11:                                               ; preds = %7, %1
  %12 = phi i64 [ %10, %7 ], [ 0, %1 ]
  %13 = phi ptr [ %8, %7 ], [ null, %1 ]
  %14 = icmp eq ptr %13, null
  %15 = select i1 %14, ptr @.serde_str, ptr %13
  %16 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %15, i64 noundef %12)
  tail call void @free(ptr noundef %13)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %16

17:                                               ; preds = %1, %51
  %18 = phi i64 [ %56, %51 ], [ %5, %1 ]
  %19 = phi i64 [ %55, %51 ], [ 1, %1 ]
  %20 = phi i64 [ %54, %51 ], [ 0, %1 ]
  %21 = load ptr, ptr %3, align 8
  %22 = getelementptr inbounds i8, ptr %21, i64 %20
  %23 = load i8, ptr %22, align 1
  %24 = zext i8 %23 to i32
  %25 = getelementptr inbounds i8, ptr %21, i64 %19
  %26 = load i8, ptr %25, align 1
  %27 = zext i8 %26 to i32
  %28 = shl nuw nsw i32 %27, 8
  %29 = or disjoint i32 %28, %24
  %30 = and i32 %27, 252
  %31 = icmp eq i32 %30, 216
  br i1 %31, label %32, label %51

32:                                               ; preds = %17
  %33 = add nsw i64 %20, 3
  %34 = icmp slt i64 %33, %18
  br i1 %34, label %35, label %51

35:                                               ; preds = %32
  %36 = getelementptr inbounds i8, ptr %21, i64 %33
  %37 = load i8, ptr %36, align 1
  %38 = zext i8 %37 to i32
  %39 = and i32 %38, 252
  %40 = icmp eq i32 %39, 220
  br i1 %40, label %41, label %51

41:                                               ; preds = %35
  %42 = shl nuw nsw i32 %38, 8
  %43 = add nsw i64 %20, 2
  %44 = getelementptr inbounds i8, ptr %21, i64 %43
  %45 = load i8, ptr %44, align 1
  %46 = zext i8 %45 to i32
  %47 = or disjoint i32 %42, %46
  %48 = shl nuw nsw i32 %29, 10
  %49 = add nsw i32 %48, -56613888
  %50 = add nuw nsw i32 %49, %47
  br label %51

51:                                               ; preds = %17, %32, %35, %41
  %52 = phi i32 [ %50, %41 ], [ %29, %35 ], [ %29, %32 ], [ %29, %17 ]
  %53 = phi i64 [ %43, %41 ], [ %20, %35 ], [ %20, %32 ], [ %20, %17 ]
  call fastcc void @up_serde_int_utf8_push(ptr noundef nonnull %2, i32 noundef %52)
  %54 = add nsw i64 %53, 2
  %55 = add nsw i64 %53, 3
  %56 = load i64, ptr %4, align 8
  %57 = icmp slt i64 %55, %56
  br i1 %57, label %17, label %7
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_utf8_push(ptr nocapture noundef %0, i32 noundef %1) unnamed_addr {
  %3 = icmp ult i32 %1, 128
  br i1 %3, label %4, label %6

4:                                                ; preds = %2
  %5 = trunc i32 %1 to i8
  br label %45

6:                                                ; preds = %2
  %7 = icmp ult i32 %1, 2048
  br i1 %7, label %8, label %15

8:                                                ; preds = %6
  %9 = lshr i32 %1, 6
  %10 = trunc i32 %9 to i8
  %11 = or disjoint i8 %10, -64
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %11)
  %12 = trunc i32 %1 to i8
  %13 = and i8 %12, 63
  %14 = or disjoint i8 %13, -128
  br label %45

15:                                               ; preds = %6
  %16 = icmp ult i32 %1, 65536
  br i1 %16, label %17, label %28

17:                                               ; preds = %15
  %18 = lshr i32 %1, 12
  %19 = trunc i32 %18 to i8
  %20 = or disjoint i8 %19, -32
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %20)
  %21 = lshr i32 %1, 6
  %22 = trunc i32 %21 to i8
  %23 = and i8 %22, 63
  %24 = or disjoint i8 %23, -128
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %24)
  %25 = trunc i32 %1 to i8
  %26 = and i8 %25, 63
  %27 = or disjoint i8 %26, -128
  br label %45

28:                                               ; preds = %15
  %29 = icmp ult i32 %1, 1114112
  br i1 %29, label %30, label %47

30:                                               ; preds = %28
  %31 = lshr i32 %1, 18
  %32 = trunc i32 %31 to i8
  %33 = or disjoint i8 %32, -16
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %33)
  %34 = lshr i32 %1, 12
  %35 = trunc i32 %34 to i8
  %36 = and i8 %35, 63
  %37 = or disjoint i8 %36, -128
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %37)
  %38 = lshr i32 %1, 6
  %39 = trunc i32 %38 to i8
  %40 = and i8 %39, 63
  %41 = or disjoint i8 %40, -128
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %41)
  %42 = trunc i32 %1 to i8
  %43 = and i8 %42, 63
  %44 = or disjoint i8 %43, -128
  br label %45

45:                                               ; preds = %4, %17, %30, %8
  %46 = phi i8 [ %14, %8 ], [ %44, %30 ], [ %27, %17 ], [ %5, %4 ]
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %46)
  br label %47

47:                                               ; preds = %45, %28
  ret void
}

; Function Attrs: nounwind optsize
define internal i64 @up_enc_latin1_enc(ptr noundef readonly %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %3 = icmp eq ptr %0, null
  %4 = select i1 %3, ptr @.serde_str, ptr %0
  br i1 %3, label %55, label %5

5:                                                ; preds = %1
  %6 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  %7 = icmp eq i64 %6, 0
  br i1 %7, label %55, label %8

8:                                                ; preds = %5, %47
  %9 = phi i64 [ %48, %47 ], [ 0, %5 ]
  %10 = add nuw i64 %9, 1
  %11 = getelementptr inbounds i8, ptr %4, i64 %9
  %12 = load i8, ptr %11, align 1
  %13 = and i8 %12, -32
  %14 = icmp eq i8 %13, -64
  %15 = icmp ult i64 %10, %6
  %16 = and i1 %15, %14
  br i1 %16, label %33, label %17

17:                                               ; preds = %8
  %18 = and i8 %12, -16
  %19 = icmp eq i8 %18, -32
  %20 = add i64 %9, 2
  %21 = icmp ult i64 %20, %6
  %22 = and i1 %21, %19
  br i1 %22, label %23, label %25

23:                                               ; preds = %17
  %24 = add i64 %9, 3
  br label %47

25:                                               ; preds = %17
  %26 = icmp ugt i8 %12, -17
  %27 = add i64 %9, 3
  %28 = icmp ult i64 %27, %6
  %29 = and i1 %28, %26
  %30 = add i64 %9, 4
  %31 = select i1 %29, i8 63, i8 %12
  %32 = select i1 %29, i64 %30, i64 %10
  br label %47

33:                                               ; preds = %8
  %34 = zext i8 %12 to i32
  %35 = shl nuw nsw i32 %34, 6
  %36 = and i32 %35, 1984
  %37 = add nuw i64 %9, 2
  %38 = getelementptr inbounds i8, ptr %4, i64 %10
  %39 = load i8, ptr %38, align 1
  %40 = and i8 %39, 63
  %41 = zext nneg i8 %40 to i32
  %42 = or disjoint i32 %36, %41
  %43 = freeze i32 %42
  %44 = icmp ult i32 %43, 256
  %45 = trunc i32 %43 to i8
  %46 = select i1 %44, i8 %45, i8 63
  br label %47

47:                                               ; preds = %25, %23, %33
  %48 = phi i64 [ %37, %33 ], [ %32, %25 ], [ %24, %23 ]
  %49 = phi i8 [ %46, %33 ], [ %31, %25 ], [ 63, %23 ]
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %49)
  %50 = icmp ult i64 %48, %6
  br i1 %50, label %8, label %51

51:                                               ; preds = %47
  %52 = load ptr, ptr %2, align 8
  %53 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %54 = load i64, ptr %53, align 8
  br label %55

55:                                               ; preds = %1, %51, %5
  %56 = phi i64 [ %54, %51 ], [ 0, %5 ], [ 0, %1 ]
  %57 = phi ptr [ %52, %51 ], [ null, %5 ], [ null, %1 ]
  %58 = tail call fastcc i64 @up_serde_int_bytes_from(ptr noundef %57, i64 noundef %56)
  tail call void @free(ptr noundef %57)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %58
}

; Function Attrs: nounwind optsize
define internal ptr @up_enc_latin1_dec(i64 noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = getelementptr inbounds %serde_UpSerdeBytes, ptr %3, i64 0, i32 1
  %5 = load i64, ptr %4, align 8
  %6 = icmp sgt i64 %5, 0
  br i1 %6, label %17, label %11

7:                                                ; preds = %17
  %8 = load ptr, ptr %2, align 8
  %9 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %10 = load i64, ptr %9, align 8
  br label %11

11:                                               ; preds = %7, %1
  %12 = phi i64 [ %10, %7 ], [ 0, %1 ]
  %13 = phi ptr [ %8, %7 ], [ null, %1 ]
  %14 = icmp eq ptr %13, null
  %15 = select i1 %14, ptr @.serde_str, ptr %13
  %16 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %15, i64 noundef %12)
  tail call void @free(ptr noundef %13)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %16

17:                                               ; preds = %1, %17
  %18 = phi i64 [ %23, %17 ], [ 0, %1 ]
  %19 = load ptr, ptr %3, align 8
  %20 = getelementptr inbounds i8, ptr %19, i64 %18
  %21 = load i8, ptr %20, align 1
  %22 = zext i8 %21 to i32
  call fastcc void @up_serde_int_utf8_push(ptr noundef nonnull %2, i32 noundef %22)
  %23 = add nuw nsw i64 %18, 1
  %24 = load i64, ptr %4, align 8
  %25 = icmp slt i64 %23, %24
  br i1 %25, label %17, label %7
}

; Function Attrs: nounwind optsize
define internal i64 @up_enc_varint_enc(i64 noundef %0) unnamed_addr {
  %2 = alloca [16 x i8], align 16
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %2)
  br label %3

3:                                                ; preds = %3, %1
  %4 = phi i64 [ %0, %1 ], [ %8, %3 ]
  %5 = phi i64 [ 0, %1 ], [ %12, %3 ]
  %6 = trunc i64 %4 to i8
  %7 = and i8 %6, 127
  %8 = lshr i64 %4, 7
  %9 = icmp ugt i64 %4, 127
  %10 = select i1 %9, i8 -128, i8 0
  %11 = or disjoint i8 %7, %10
  %12 = add nuw nsw i64 %5, 1
  %13 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 %5
  store i8 %11, ptr %13, align 1
  %14 = icmp ult i64 %5, 9
  %15 = and i1 %9, %14
  br i1 %15, label %3, label %16

16:                                               ; preds = %3
  %17 = call fastcc i64 @up_serde_int_bytes_from(ptr noundef nonnull %2, i64 noundef %12)
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %2)
  ret i64 %17
}

; Function Attrs: nounwind optsize
define internal i64 @up_enc_varint_dec(i64 noundef %0) unnamed_addr {
  %2 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %3 = getelementptr inbounds %serde_UpSerdeBytes, ptr %2, i64 0, i32 1
  %4 = load i64, ptr %3, align 8
  %5 = icmp slt i64 %4, 1
  br i1 %5, label %25, label %6

6:                                                ; preds = %1
  %7 = load ptr, ptr %2, align 8
  %8 = add nsw i64 %4, -1
  %9 = tail call i64 @llvm.umin.i64(i64 %8, i64 9)
  br label %10

10:                                               ; preds = %6, %21
  %11 = phi i64 [ 0, %6 ], [ %22, %21 ]
  %12 = phi i64 [ 0, %6 ], [ %23, %21 ]
  %13 = phi i64 [ 0, %6 ], [ %19, %21 ]
  %14 = getelementptr inbounds i8, ptr %7, i64 %12
  %15 = load i8, ptr %14, align 1
  %16 = and i8 %15, 127
  %17 = zext nneg i8 %16 to i64
  %18 = shl i64 %17, %11
  %19 = or i64 %18, %13
  %20 = icmp slt i8 %15, 0
  br i1 %20, label %21, label %26

21:                                               ; preds = %10
  %22 = add nuw nsw i64 %11, 7
  %23 = add nuw nsw i64 %12, 1
  %24 = icmp eq i64 %12, %9
  br i1 %24, label %25, label %10

25:                                               ; preds = %21, %1
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.18, i32 noundef 0, i32 noundef 0)
  br label %26

26:                                               ; preds = %10, %25
  %27 = phi i64 [ 0, %25 ], [ %19, %10 ]
  ret i64 %27
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind optsize willreturn memory(none)
define internal noundef i64 @up_enc_zigzag_enc(i64 noundef %0) unnamed_addr {
  %2 = shl i64 %0, 1
  %3 = ashr i64 %0, 63
  %4 = xor i64 %2, %3
  ret i64 %4
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind optsize willreturn memory(none)
define internal i64 @up_enc_zigzag_dec(i64 noundef %0) unnamed_addr {
  %2 = lshr i64 %0, 1
  %3 = and i64 %0, 1
  %4 = sub nsw i64 0, %3
  %5 = xor i64 %2, %4
  ret i64 %5
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_jsonl_parse(ptr noundef %0) unnamed_addr {
  %2 = alloca ptr, align 8
  %3 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  %4 = icmp eq ptr %0, null
  br i1 %4, label %8, label %5

5:                                                ; preds = %1
  %6 = load i8, ptr %0, align 1
  %7 = icmp eq i8 %6, 0
  br i1 %7, label %40, label %10

8:                                                ; preds = %1
  %9 = tail call i64 @up_json_wrap(ptr noundef %3, i8 noundef signext 1)
  br label %42

10:                                               ; preds = %5, %16
  %11 = phi i8 [ %17, %16 ], [ %6, %5 ]
  %12 = phi ptr [ %18, %16 ], [ %0, %5 ]
  switch i8 %11, label %19 [
    i8 32, label %13
    i8 9, label %13
    i8 13, label %13
    i8 10, label %13
    i8 0, label %40
  ]

13:                                               ; preds = %10, %10, %10, %10
  %14 = getelementptr inbounds i8, ptr %12, i64 1
  %15 = load i8, ptr %14, align 1
  br label %16

16:                                               ; preds = %13, %32
  %17 = phi i8 [ %15, %13 ], [ %38, %32 ]
  %18 = phi ptr [ %14, %13 ], [ %37, %32 ]
  br label %10

19:                                               ; preds = %10
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %2)
  store ptr %12, ptr %2, align 8
  %20 = call ptr @up_json_parse_value(ptr noundef nonnull %2, i32 noundef 0)
  %21 = icmp eq ptr %20, null
  br i1 %21, label %30, label %22

22:                                               ; preds = %19
  %23 = load ptr, ptr %2, align 8
  br label %24

24:                                               ; preds = %22, %27
  %25 = phi ptr [ %23, %22 ], [ %28, %27 ]
  %26 = load i8, ptr %25, align 1
  switch i8 %26, label %29 [
    i8 32, label %27
    i8 9, label %27
    i8 13, label %27
    i8 0, label %32
    i8 10, label %32
  ]

27:                                               ; preds = %24, %24, %24
  %28 = getelementptr inbounds i8, ptr %25, i64 1
  store ptr %28, ptr %2, align 8
  br label %24

29:                                               ; preds = %24
  call void @up_json_free_node(ptr noundef nonnull %20)
  br label %30

30:                                               ; preds = %19, %29
  %31 = phi ptr [ @.serde_str.20, %29 ], [ @.serde_str.19, %19 ]
  call void @up_json_free_node(ptr noundef %3)
  call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull %31, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %2)
  br label %42

32:                                               ; preds = %24, %24
  call void @up_json_arr_append(ptr noundef %3, ptr noundef nonnull %20)
  %33 = load ptr, ptr %2, align 8
  %34 = load i8, ptr %33, align 1
  %35 = icmp eq i8 %34, 10
  %36 = zext i1 %35 to i64
  %37 = getelementptr inbounds i8, ptr %33, i64 %36
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %2)
  %38 = load i8, ptr %37, align 1
  %39 = icmp eq i8 %38, 0
  br i1 %39, label %40, label %16

40:                                               ; preds = %32, %10, %5
  %41 = call i64 @up_json_wrap(ptr noundef %3, i8 noundef signext 1)
  br label %42

42:                                               ; preds = %30, %40, %8
  %43 = phi i64 [ %9, %8 ], [ %41, %40 ], [ 0, %30 ]
  ret i64 %43
}

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal ptr @up_serde_jsonl_stringify(i64 noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = tail call ptr @up_json_node_of(i64 noundef %0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = icmp eq ptr %3, null
  br i1 %4, label %29, label %5

5:                                                ; preds = %1
  %6 = load i8, ptr %3, align 8
  %7 = icmp eq i8 %6, 6
  br i1 %7, label %8, label %27

8:                                                ; preds = %5
  %9 = getelementptr inbounds %serde_UpSerdeJNode, ptr %3, i64 0, i32 7
  %10 = load i64, ptr %9, align 8
  %11 = icmp sgt i64 %10, 0
  br i1 %11, label %12, label %29

12:                                               ; preds = %8
  %13 = getelementptr inbounds %serde_UpSerdeJNode, ptr %3, i64 0, i32 6
  br label %16

14:                                               ; preds = %20
  %15 = icmp sgt i64 %25, 0
  br i1 %15, label %28, label %29

16:                                               ; preds = %12, %20
  %17 = phi i64 [ 0, %12 ], [ %24, %20 ]
  %18 = icmp eq i64 %17, 0
  br i1 %18, label %20, label %19

19:                                               ; preds = %16
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 10)
  br label %20

20:                                               ; preds = %19, %16
  %21 = load ptr, ptr %13, align 8
  %22 = getelementptr inbounds ptr, ptr %21, i64 %17
  %23 = load ptr, ptr %22, align 8
  call void @up_json_stringify_node(ptr noundef nonnull %2, ptr noundef %23)
  %24 = add nuw nsw i64 %17, 1
  %25 = load i64, ptr %9, align 8
  %26 = icmp slt i64 %24, %25
  br i1 %26, label %16, label %14

27:                                               ; preds = %5
  call void @up_json_stringify_node(ptr noundef nonnull %2, ptr noundef nonnull %3)
  br label %28

28:                                               ; preds = %14, %27
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 10)
  br label %29

29:                                               ; preds = %28, %8, %1, %14
  %30 = load ptr, ptr %2, align 8
  %31 = icmp eq ptr %30, null
  %32 = select i1 %31, ptr @.serde_str, ptr %30
  %33 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %34 = load i64, ptr %33, align 8
  %35 = call ptr @up_str_copy_scope(ptr noundef nonnull %32, i64 noundef %34)
  %36 = load ptr, ptr %2, align 8
  call void @free(ptr noundef %36)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %35
}

; Function Attrs: optsize

; Function Attrs: nofree norecurse nosync nounwind optsize memory(read, inaccessiblemem: none)
define internal i64 @up_serde_jsonl_count(ptr noundef readonly %0) unnamed_addr {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %28, label %3

3:                                                ; preds = %1
  %4 = load i8, ptr %0, align 1
  %5 = icmp eq i8 %4, 0
  br i1 %5, label %28, label %6

6:                                                ; preds = %3, %19
  %7 = phi i8 [ %26, %19 ], [ %4, %3 ]
  %8 = phi ptr [ %25, %19 ], [ %0, %3 ]
  %9 = phi i64 [ %22, %19 ], [ 0, %3 ]
  br label %10

10:                                               ; preds = %6, %15
  %11 = phi i8 [ %18, %15 ], [ %7, %6 ]
  %12 = phi ptr [ %17, %15 ], [ %8, %6 ]
  %13 = phi i32 [ %16, %15 ], [ 0, %6 ]
  switch i8 %11, label %14 [
    i8 0, label %19
    i8 10, label %19
    i8 32, label %15
    i8 9, label %15
    i8 13, label %15
  ]

14:                                               ; preds = %10
  br label %15

15:                                               ; preds = %10, %10, %10, %14
  %16 = phi i32 [ 1, %14 ], [ %13, %10 ], [ %13, %10 ], [ %13, %10 ]
  %17 = getelementptr inbounds i8, ptr %12, i64 1
  %18 = load i8, ptr %17, align 1
  br label %10

19:                                               ; preds = %10, %10
  %20 = icmp ne i32 %13, 0
  %21 = zext i1 %20 to i64
  %22 = add nuw nsw i64 %9, %21
  %23 = icmp eq i8 %11, 10
  %24 = zext i1 %23 to i64
  %25 = getelementptr inbounds i8, ptr %12, i64 %24
  %26 = load i8, ptr %25, align 1
  %27 = icmp eq i8 %26, 0
  br i1 %27, label %28, label %6

28:                                               ; preds = %19, %3, %1
  %29 = phi i64 [ 0, %1 ], [ 0, %3 ], [ %22, %19 ]
  ret i64 %29
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_csv_parse(ptr noundef %0, ptr noundef readonly %1) unnamed_addr {
  %3 = icmp eq ptr %1, null
  br i1 %3, label %8, label %4

4:                                                ; preds = %2
  %5 = load i8, ptr %1, align 1
  %6 = icmp eq i8 %5, 0
  %7 = select i1 %6, i8 44, i8 %5
  br label %8

8:                                                ; preds = %4, %2
  %9 = phi i8 [ 44, %2 ], [ %7, %4 ]
  %10 = tail call fastcc ptr @up_serde_int_csv_parse_rows(ptr noundef %0, i8 noundef signext %9)
  %11 = tail call i64 @up_json_wrap(ptr noundef %10, i8 noundef signext 1)
  ret i64 %11
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_csv_parse_rows(ptr noundef readonly %0, i8 noundef signext %1) unnamed_addr {
  %3 = alloca %serde_UpSerdeSB, align 8
  %4 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  %5 = icmp eq ptr %0, null
  br i1 %5, label %95, label %6

6:                                                ; preds = %2
  %7 = load i8, ptr %0, align 1
  switch i8 %7, label %19 [
    i8 0, label %95
    i8 -17, label %8
  ]

8:                                                ; preds = %6
  %9 = getelementptr inbounds i8, ptr %0, i64 1
  %10 = load i8, ptr %9, align 1
  %11 = icmp eq i8 %10, -69
  br i1 %11, label %12, label %23

12:                                               ; preds = %8
  %13 = getelementptr inbounds i8, ptr %0, i64 2
  %14 = load i8, ptr %13, align 1
  %15 = icmp eq i8 %14, -65
  %16 = select i1 %15, i64 3, i64 0
  %17 = getelementptr inbounds i8, ptr %0, i64 %16
  %18 = load i8, ptr %17, align 1
  br label %19

19:                                               ; preds = %12, %6
  %20 = phi i8 [ %7, %6 ], [ %18, %12 ]
  %21 = phi ptr [ %0, %6 ], [ %17, %12 ]
  %22 = icmp eq i8 %20, 0
  br i1 %22, label %95, label %23

23:                                               ; preds = %8, %19
  %24 = phi ptr [ %21, %19 ], [ %0, %8 ]
  %25 = getelementptr inbounds %serde_UpSerdeSB, ptr %3, i64 0, i32 1
  br label %26

26:                                               ; preds = %23, %85
  %27 = phi ptr [ %24, %23 ], [ %92, %85 ]
  %28 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  br label %29

29:                                               ; preds = %83, %26
  %30 = phi ptr [ %27, %26 ], [ %84, %83 ]
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %31 = load i8, ptr %30, align 1
  %32 = freeze i8 %31
  %33 = icmp eq i8 %32, 34
  br i1 %33, label %36, label %34

34:                                               ; preds = %29
  %35 = icmp eq i8 %32, %1
  br i1 %35, label %74, label %66

36:                                               ; preds = %29
  %37 = getelementptr inbounds i8, ptr %30, i64 1
  br label %38

38:                                               ; preds = %49, %36
  %39 = phi ptr [ %37, %36 ], [ %50, %49 ]
  %40 = load i8, ptr %39, align 1
  switch i8 %40, label %47 [
    i8 0, label %53
    i8 34, label %41
  ]

41:                                               ; preds = %38
  %42 = getelementptr inbounds i8, ptr %39, i64 1
  %43 = load i8, ptr %42, align 1
  %44 = icmp eq i8 %43, 34
  br i1 %44, label %45, label %51

45:                                               ; preds = %41
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext 34)
  %46 = getelementptr inbounds i8, ptr %39, i64 2
  br label %49

47:                                               ; preds = %38
  %48 = getelementptr inbounds i8, ptr %39, i64 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext %40)
  br label %49

49:                                               ; preds = %47, %45
  %50 = phi ptr [ %46, %45 ], [ %48, %47 ]
  br label %38

51:                                               ; preds = %41
  %52 = getelementptr inbounds i8, ptr %39, i64 1
  br label %53

53:                                               ; preds = %38, %51
  %54 = phi i8 [ %43, %51 ], [ %40, %38 ]
  %55 = phi ptr [ %52, %51 ], [ %39, %38 ]
  %56 = freeze i8 %54
  %57 = icmp eq i8 %56, %1
  br i1 %57, label %74, label %58

58:                                               ; preds = %53, %61
  %59 = phi i8 [ %64, %61 ], [ %56, %53 ]
  %60 = phi ptr [ %62, %61 ], [ %55, %53 ]
  switch i8 %59, label %61 [
    i8 13, label %74
    i8 10, label %74
    i8 0, label %74
  ]

61:                                               ; preds = %58
  %62 = getelementptr inbounds i8, ptr %60, i64 1
  %63 = load i8, ptr %62, align 1
  %64 = freeze i8 %63
  %65 = icmp eq i8 %64, %1
  br i1 %65, label %74, label %58

66:                                               ; preds = %34, %69
  %67 = phi i8 [ %72, %69 ], [ %32, %34 ]
  %68 = phi ptr [ %70, %69 ], [ %30, %34 ]
  switch i8 %67, label %69 [
    i8 13, label %74
    i8 10, label %74
    i8 0, label %74
  ]

69:                                               ; preds = %66
  %70 = getelementptr inbounds i8, ptr %68, i64 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext %67)
  %71 = load i8, ptr %70, align 1
  %72 = freeze i8 %71
  %73 = icmp eq i8 %72, %1
  br i1 %73, label %74, label %66

74:                                               ; preds = %69, %66, %66, %66, %61, %58, %58, %58, %34, %53
  %75 = phi ptr [ %55, %53 ], [ %30, %34 ], [ %62, %61 ], [ %60, %58 ], [ %60, %58 ], [ %60, %58 ], [ %70, %69 ], [ %68, %66 ], [ %68, %66 ], [ %68, %66 ]
  %76 = load ptr, ptr %3, align 8
  %77 = icmp eq ptr %76, null
  %78 = select i1 %77, ptr @.serde_str, ptr %76
  %79 = load i64, ptr %25, align 8
  %80 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %78, i64 noundef %79)
  tail call void @up_json_arr_append(ptr noundef %28, ptr noundef %80)
  tail call void @free(ptr noundef %76)
  %81 = load i8, ptr %75, align 1
  %82 = icmp eq i8 %81, %1
  br i1 %82, label %83, label %85

83:                                               ; preds = %74
  %84 = getelementptr inbounds i8, ptr %75, i64 1
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  br label %29

85:                                               ; preds = %74
  %86 = icmp eq i8 %81, 13
  %87 = zext i1 %86 to i64
  %88 = getelementptr inbounds i8, ptr %75, i64 %87
  %89 = load i8, ptr %88, align 1
  %90 = icmp eq i8 %89, 10
  %91 = zext i1 %90 to i64
  %92 = getelementptr inbounds i8, ptr %88, i64 %91
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  tail call void @up_json_arr_append(ptr noundef %4, ptr noundef %28)
  %93 = load i8, ptr %92, align 1
  %94 = icmp eq i8 %93, 0
  br i1 %94, label %95, label %26

95:                                               ; preds = %85, %19, %6, %2
  ret ptr %4
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_csv_parse_records(ptr noundef %0, ptr noundef readonly %1) unnamed_addr {
  %3 = icmp eq ptr %1, null
  br i1 %3, label %8, label %4

4:                                                ; preds = %2
  %5 = load i8, ptr %1, align 1
  %6 = icmp eq i8 %5, 0
  %7 = select i1 %6, i8 44, i8 %5
  br label %8

8:                                                ; preds = %4, %2
  %9 = phi i8 [ 44, %2 ], [ %7, %4 ]
  %10 = tail call fastcc i64 @up_serde_int_csv_records_impl(ptr noundef %0, i8 noundef signext %9, i32 noundef 0)
  ret i64 %10
}

; Function Attrs: nounwind optsize
define internal fastcc i64 @up_serde_int_csv_records_impl(ptr noundef %0, i8 noundef signext %1, i32 noundef %2) unnamed_addr {
  %4 = tail call fastcc ptr @up_serde_int_csv_parse_rows(ptr noundef %0, i8 noundef signext %1)
  %5 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  %6 = getelementptr inbounds %serde_UpSerdeJNode, ptr %4, i64 0, i32 7
  %7 = load i64, ptr %6, align 8
  %8 = icmp sgt i64 %7, 1
  br i1 %8, label %9, label %70

9:                                                ; preds = %3
  %10 = getelementptr inbounds %serde_UpSerdeJNode, ptr %4, i64 0, i32 6
  %11 = load ptr, ptr %10, align 8
  %12 = load ptr, ptr %11, align 8
  %13 = getelementptr inbounds %serde_UpSerdeJNode, ptr %12, i64 0, i32 7
  %14 = getelementptr inbounds %serde_UpSerdeJNode, ptr %12, i64 0, i32 6
  %15 = icmp eq i32 %2, 0
  br label %16

16:                                               ; preds = %9, %27
  %17 = phi i64 [ 1, %9 ], [ %28, %27 ]
  %18 = load ptr, ptr %10, align 8
  %19 = getelementptr inbounds ptr, ptr %18, i64 %17
  %20 = load ptr, ptr %19, align 8
  %21 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %22 = load i64, ptr %13, align 8
  %23 = icmp sgt i64 %22, 0
  br i1 %23, label %24, label %27

24:                                               ; preds = %16
  %25 = getelementptr inbounds %serde_UpSerdeJNode, ptr %20, i64 0, i32 7
  %26 = getelementptr inbounds %serde_UpSerdeJNode, ptr %20, i64 0, i32 6
  br label %31

27:                                               ; preds = %65, %16
  tail call void @up_json_arr_append(ptr noundef %5, ptr noundef %21)
  %28 = add nuw nsw i64 %17, 1
  %29 = load i64, ptr %6, align 8
  %30 = icmp slt i64 %28, %29
  br i1 %30, label %16, label %70

31:                                               ; preds = %24, %65
  %32 = phi i64 [ 0, %24 ], [ %67, %65 ]
  %33 = load ptr, ptr %14, align 8
  %34 = getelementptr inbounds ptr, ptr %33, i64 %32
  %35 = load ptr, ptr %34, align 8
  %36 = load i8, ptr %35, align 8
  %37 = icmp eq i8 %36, 5
  br i1 %37, label %38, label %43

38:                                               ; preds = %31
  %39 = getelementptr inbounds %serde_UpSerdeJNode, ptr %35, i64 0, i32 4
  %40 = load ptr, ptr %39, align 8
  %41 = icmp eq ptr %40, null
  %42 = select i1 %41, ptr @.serde_str, ptr %40
  br label %43

43:                                               ; preds = %38, %31
  %44 = phi ptr [ @.serde_str, %31 ], [ %42, %38 ]
  %45 = load i64, ptr %25, align 8
  %46 = icmp slt i64 %32, %45
  br i1 %46, label %47, label %58

47:                                               ; preds = %43
  %48 = load ptr, ptr %26, align 8
  %49 = getelementptr inbounds ptr, ptr %48, i64 %32
  %50 = load ptr, ptr %49, align 8
  %51 = load i8, ptr %50, align 8
  %52 = icmp eq i8 %51, 5
  br i1 %52, label %53, label %58

53:                                               ; preds = %47
  %54 = getelementptr inbounds %serde_UpSerdeJNode, ptr %50, i64 0, i32 4
  %55 = load ptr, ptr %54, align 8
  %56 = icmp eq ptr %55, null
  %57 = select i1 %56, ptr @.serde_str, ptr %55
  br label %58

58:                                               ; preds = %53, %43, %47
  %59 = phi ptr [ @.serde_str, %47 ], [ @.serde_str, %43 ], [ %57, %53 ]
  %60 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %59)
  br i1 %15, label %63, label %61

61:                                               ; preds = %58
  %62 = tail call fastcc ptr @up_serde_int_infer_scalar(ptr noundef nonnull %59, i64 noundef %60)
  br label %65

63:                                               ; preds = %58
  %64 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %59, i64 noundef %60)
  br label %65

65:                                               ; preds = %63, %61
  %66 = phi ptr [ %62, %61 ], [ %64, %63 ]
  tail call void @up_json_obj_set_node(ptr noundef %21, ptr noundef nonnull %44, ptr noundef %66)
  %67 = add nuw nsw i64 %32, 1
  %68 = load i64, ptr %13, align 8
  %69 = icmp slt i64 %67, %68
  br i1 %69, label %31, label %27

70:                                               ; preds = %27, %3
  tail call void @up_json_free_node(ptr noundef nonnull %4)
  %71 = tail call i64 @up_json_wrap(ptr noundef %5, i8 noundef signext 1)
  ret i64 %71
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_csv_parse_typed(ptr noundef %0, ptr noundef readonly %1) unnamed_addr {
  %3 = icmp eq ptr %1, null
  br i1 %3, label %8, label %4

4:                                                ; preds = %2
  %5 = load i8, ptr %1, align 1
  %6 = icmp eq i8 %5, 0
  %7 = select i1 %6, i8 44, i8 %5
  br label %8

8:                                                ; preds = %4, %2
  %9 = phi i8 [ 44, %2 ], [ %7, %4 ]
  %10 = tail call fastcc i64 @up_serde_int_csv_records_impl(ptr noundef %0, i8 noundef signext %9, i32 noundef 1)
  ret i64 %10
}

; Function Attrs: nounwind optsize
define internal ptr @up_serde_csv_stringify(i64 noundef %0, ptr noundef readonly %1) unnamed_addr {
  %3 = alloca %serde_UpSerdeSB, align 8
  %4 = alloca %serde_UpSerdeSB, align 8
  %5 = alloca %serde_UpSerdeSB, align 8
  %6 = icmp eq ptr %1, null
  br i1 %6, label %11, label %7

7:                                                ; preds = %2
  %8 = load i8, ptr %1, align 1
  %9 = icmp eq i8 %8, 0
  %10 = select i1 %9, i8 44, i8 %8
  br label %11

11:                                               ; preds = %7, %2
  %12 = phi i8 [ 44, %2 ], [ %10, %7 ]
  %13 = tail call ptr @up_json_node_of(i64 noundef %0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %14 = icmp eq ptr %13, null
  br i1 %14, label %22, label %15

15:                                               ; preds = %11
  %16 = load i8, ptr %13, align 8
  %17 = icmp eq i8 %16, 6
  br i1 %17, label %18, label %22

18:                                               ; preds = %15
  %19 = getelementptr inbounds %serde_UpSerdeJNode, ptr %13, i64 0, i32 7
  %20 = load i64, ptr %19, align 8
  %21 = icmp eq i64 %20, 0
  br i1 %21, label %22, label %24

22:                                               ; preds = %18, %15, %11
  %23 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.serde_str, i64 noundef 0)
  br label %123

24:                                               ; preds = %18
  %25 = getelementptr inbounds %serde_UpSerdeJNode, ptr %13, i64 0, i32 6
  %26 = load ptr, ptr %25, align 8
  %27 = load ptr, ptr %26, align 8
  %28 = load i8, ptr %27, align 8
  %29 = icmp eq i8 %28, 7
  br i1 %29, label %32, label %30

30:                                               ; preds = %24
  %31 = icmp sgt i64 %20, 0
  br i1 %31, label %85, label %116

32:                                               ; preds = %24
  %33 = getelementptr inbounds %serde_UpSerdeJNode, ptr %27, i64 0, i32 7
  %34 = load i64, ptr %33, align 8
  %35 = icmp sgt i64 %34, 0
  br i1 %35, label %36, label %38

36:                                               ; preds = %32
  %37 = getelementptr inbounds %serde_UpSerdeJNode, ptr %27, i64 0, i32 5
  br label %43

38:                                               ; preds = %47, %32
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext 10)
  %39 = load i64, ptr %19, align 8
  %40 = icmp sgt i64 %39, 0
  br i1 %40, label %41, label %116

41:                                               ; preds = %38
  %42 = getelementptr inbounds %serde_UpSerdeJNode, ptr %27, i64 0, i32 5
  br label %54

43:                                               ; preds = %36, %47
  %44 = phi i64 [ 0, %36 ], [ %51, %47 ]
  %45 = icmp eq i64 %44, 0
  br i1 %45, label %47, label %46

46:                                               ; preds = %43
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext %12)
  br label %47

47:                                               ; preds = %46, %43
  %48 = load ptr, ptr %37, align 8
  %49 = getelementptr inbounds ptr, ptr %48, i64 %44
  %50 = load ptr, ptr %49, align 8
  call fastcc void @up_serde_int_csv_write_field(ptr noundef nonnull %3, ptr noundef %50, i8 noundef signext %12)
  %51 = add nuw nsw i64 %44, 1
  %52 = load i64, ptr %33, align 8
  %53 = icmp slt i64 %51, %52
  br i1 %53, label %43, label %38

54:                                               ; preds = %41, %61
  %55 = phi i64 [ 0, %41 ], [ %62, %61 ]
  %56 = load ptr, ptr %25, align 8
  %57 = getelementptr inbounds ptr, ptr %56, i64 %55
  %58 = load ptr, ptr %57, align 8
  %59 = load i64, ptr %33, align 8
  %60 = icmp sgt i64 %59, 0
  br i1 %60, label %65, label %61

61:                                               ; preds = %77, %54
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext 10)
  %62 = add nuw nsw i64 %55, 1
  %63 = load i64, ptr %19, align 8
  %64 = icmp slt i64 %62, %63
  br i1 %64, label %54, label %116

65:                                               ; preds = %54, %77
  %66 = phi i64 [ %82, %77 ], [ 0, %54 ]
  %67 = icmp eq i64 %66, 0
  br i1 %67, label %69, label %68

68:                                               ; preds = %65
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext %12)
  br label %69

69:                                               ; preds = %68, %65
  %70 = load i8, ptr %58, align 8
  %71 = icmp eq i8 %70, 7
  br i1 %71, label %72, label %77

72:                                               ; preds = %69
  %73 = load ptr, ptr %42, align 8
  %74 = getelementptr inbounds ptr, ptr %73, i64 %66
  %75 = load ptr, ptr %74, align 8
  %76 = tail call ptr @up_json_obj_find(ptr noundef nonnull %58, ptr noundef %75)
  br label %77

77:                                               ; preds = %69, %72
  %78 = phi ptr [ %76, %72 ], [ null, %69 ]
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %4)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %4, i8 0, i64 24, i1 false)
  call fastcc void @up_serde_int_scalar_to_sb(ptr noundef nonnull %4, ptr noundef %78)
  %79 = load ptr, ptr %4, align 8
  %80 = icmp eq ptr %79, null
  %81 = select i1 %80, ptr @.serde_str, ptr %79
  call fastcc void @up_serde_int_csv_write_field(ptr noundef nonnull %3, ptr noundef nonnull %81, i8 noundef signext %12)
  tail call void @free(ptr noundef %79)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %4)
  %82 = add nuw nsw i64 %66, 1
  %83 = load i64, ptr %33, align 8
  %84 = icmp slt i64 %82, %83
  br i1 %84, label %65, label %61

85:                                               ; preds = %30, %112
  %86 = phi i64 [ %113, %112 ], [ 0, %30 ]
  %87 = load ptr, ptr %25, align 8
  %88 = getelementptr inbounds ptr, ptr %87, i64 %86
  %89 = load ptr, ptr %88, align 8
  %90 = load i8, ptr %89, align 8
  %91 = icmp eq i8 %90, 6
  br i1 %91, label %92, label %112

92:                                               ; preds = %85
  %93 = getelementptr inbounds %serde_UpSerdeJNode, ptr %89, i64 0, i32 7
  %94 = load i64, ptr %93, align 8
  %95 = icmp sgt i64 %94, 0
  br i1 %95, label %96, label %112

96:                                               ; preds = %92
  %97 = getelementptr inbounds %serde_UpSerdeJNode, ptr %89, i64 0, i32 6
  br label %98

98:                                               ; preds = %96, %102
  %99 = phi i64 [ 0, %96 ], [ %109, %102 ]
  %100 = icmp eq i64 %99, 0
  br i1 %100, label %102, label %101

101:                                              ; preds = %98
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext %12)
  br label %102

102:                                              ; preds = %101, %98
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %5)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %5, i8 0, i64 24, i1 false)
  %103 = load ptr, ptr %97, align 8
  %104 = getelementptr inbounds ptr, ptr %103, i64 %99
  %105 = load ptr, ptr %104, align 8
  call fastcc void @up_serde_int_scalar_to_sb(ptr noundef nonnull %5, ptr noundef %105)
  %106 = load ptr, ptr %5, align 8
  %107 = icmp eq ptr %106, null
  %108 = select i1 %107, ptr @.serde_str, ptr %106
  call fastcc void @up_serde_int_csv_write_field(ptr noundef nonnull %3, ptr noundef nonnull %108, i8 noundef signext %12)
  tail call void @free(ptr noundef %106)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %5)
  %109 = add nuw nsw i64 %99, 1
  %110 = load i64, ptr %93, align 8
  %111 = icmp slt i64 %109, %110
  br i1 %111, label %98, label %112

112:                                              ; preds = %102, %92, %85
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %3, i8 noundef signext 10)
  %113 = add nuw nsw i64 %86, 1
  %114 = load i64, ptr %19, align 8
  %115 = icmp slt i64 %113, %114
  br i1 %115, label %85, label %116

116:                                              ; preds = %112, %61, %30, %38
  %117 = load ptr, ptr %3, align 8
  %118 = icmp eq ptr %117, null
  %119 = select i1 %118, ptr @.serde_str, ptr %117
  %120 = getelementptr inbounds %serde_UpSerdeSB, ptr %3, i64 0, i32 1
  %121 = load i64, ptr %120, align 8
  %122 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %119, i64 noundef %121)
  tail call void @free(ptr noundef %117)
  br label %123

123:                                              ; preds = %116, %22
  %124 = phi ptr [ %23, %22 ], [ %122, %116 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  ret ptr %124
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_csv_write_field(ptr nocapture noundef %0, ptr noundef readonly %1, i8 noundef signext %2) unnamed_addr {
  %4 = icmp eq ptr %1, null
  br i1 %4, label %30, label %5

5:                                                ; preds = %3
  %6 = load i8, ptr %1, align 1
  %7 = freeze i8 %6
  %8 = icmp eq i8 %7, 0
  br i1 %8, label %19, label %9

9:                                                ; preds = %5, %14
  %10 = phi i8 [ %17, %14 ], [ %7, %5 ]
  %11 = phi ptr [ %15, %14 ], [ %1, %5 ]
  %12 = icmp eq i8 %10, %2
  br i1 %12, label %21, label %13

13:                                               ; preds = %9
  switch i8 %10, label %14 [
    i8 34, label %21
    i8 13, label %21
    i8 10, label %21
  ]

14:                                               ; preds = %13
  %15 = getelementptr inbounds i8, ptr %11, i64 1
  %16 = load i8, ptr %15, align 1
  %17 = freeze i8 %16
  %18 = icmp eq i8 %17, 0
  br i1 %18, label %19, label %9

19:                                               ; preds = %14, %5
  %20 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %1)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %1, i64 noundef %20)
  br label %30

21:                                               ; preds = %9, %13, %13, %13
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 34)
  br label %22

22:                                               ; preds = %28, %21
  %23 = phi ptr [ %1, %21 ], [ %29, %28 ]
  %24 = load i8, ptr %23, align 1
  switch i8 %24, label %27 [
    i8 0, label %25
    i8 34, label %26
  ]

25:                                               ; preds = %22
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 34)
  br label %30

26:                                               ; preds = %22
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.40, i64 noundef 2)
  br label %28

27:                                               ; preds = %22
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %24)
  br label %28

28:                                               ; preds = %26, %27
  %29 = getelementptr inbounds i8, ptr %23, i64 1
  br label %22

30:                                               ; preds = %19, %25, %3
  ret void
}

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_scalar_to_sb(ptr nocapture noundef %0, ptr noundef readonly %1) unnamed_addr {
  %3 = alloca [32 x i8], align 16
  %4 = alloca [64 x i8], align 16
  %5 = icmp eq ptr %1, null
  br i1 %5, label %30, label %6

6:                                                ; preds = %2
  %7 = load i8, ptr %1, align 8
  switch i8 %7, label %30 [
    i8 5, label %24
    i8 2, label %8
    i8 3, label %14
    i8 4, label %19
  ]

8:                                                ; preds = %6
  %9 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 1
  %10 = load i8, ptr %9, align 1
  %11 = icmp eq i8 %10, 0
  %12 = select i1 %11, ptr @.serde_str.12, ptr @.serde_str.11
  %13 = select i1 %11, i64 5, i64 4
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %12, i64 noundef %13)
  br label %30

14:                                               ; preds = %6
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %3)
  %15 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 2
  %16 = load i64, ptr %15, align 8
  %17 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %3, i64 noundef 32, ptr noundef nonnull @.serde_str.9, i64 noundef %16)
  %18 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %3)
  call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %3, i64 noundef %18)
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %3)
  br label %30

19:                                               ; preds = %6
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull %4)
  %20 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 3
  %21 = load double, ptr %20, align 8
  %22 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %4, i64 noundef 64, ptr noundef nonnull @.serde_str.10, double noundef %21)
  %23 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %4)
  call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %4, i64 noundef %23)
  call void @llvm.lifetime.end.p0(i64 64, ptr nonnull %4)
  br label %30

24:                                               ; preds = %6
  %25 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 4
  %26 = load ptr, ptr %25, align 8
  %27 = icmp eq ptr %26, null
  br i1 %27, label %30, label %28

28:                                               ; preds = %24
  %29 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %26)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %26, i64 noundef %29)
  br label %30

30:                                               ; preds = %6, %14, %24, %28, %19, %2, %8
  ret void
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_csv_parse_tsv(ptr noundef %0) unnamed_addr {
  %2 = tail call fastcc ptr @up_serde_int_csv_parse_rows(ptr noundef %0, i8 noundef signext 9)
  %3 = tail call i64 @up_json_wrap(ptr noundef %2, i8 noundef signext 1)
  ret i64 %3
}

; Function Attrs: nounwind optsize
define internal ptr @up_serde_csv_stringify_tsv(i64 noundef %0) unnamed_addr {
  %2 = tail call ptr @up_serde_csv_stringify(i64 noundef %0, ptr noundef nonnull @.serde_str.21)
  ret ptr %2
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_ini_parse(ptr noundef %0) unnamed_addr {
  %2 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %3 = icmp eq ptr %0, null
  br i1 %3, label %161, label %4

4:                                                ; preds = %1
  %5 = load i8, ptr %0, align 1
  %6 = icmp eq i8 %5, 0
  br i1 %6, label %161, label %7

7:                                                ; preds = %4, %153
  %8 = phi i8 [ %159, %153 ], [ %5, %4 ]
  %9 = phi ptr [ %158, %153 ], [ %0, %4 ]
  %10 = phi ptr [ %154, %153 ], [ %2, %4 ]
  %11 = ptrtoint ptr %9 to i64
  br label %12

12:                                               ; preds = %7, %15
  %13 = phi i8 [ %17, %15 ], [ %8, %7 ]
  %14 = phi ptr [ %16, %15 ], [ %9, %7 ]
  switch i8 %13, label %18 [
    i8 32, label %15
    i8 9, label %15
    i8 13, label %15
    i8 10, label %15
    i8 0, label %161
  ]

15:                                               ; preds = %12, %12, %12, %12
  %16 = getelementptr inbounds i8, ptr %14, i64 1
  %17 = load i8, ptr %16, align 1
  br label %12

18:                                               ; preds = %12, %22
  %19 = phi i8 [ %26, %22 ], [ %13, %12 ]
  %20 = phi ptr [ %24, %22 ], [ %14, %12 ]
  %21 = phi i64 [ %23, %22 ], [ 0, %12 ]
  switch i8 %19, label %22 [
    i8 0, label %27
    i8 10, label %27
    i8 13, label %27
  ]

22:                                               ; preds = %18
  %23 = add nuw nsw i64 %21, 1
  %24 = getelementptr i8, ptr %20, i64 1
  %25 = getelementptr inbounds i8, ptr %14, i64 %23
  %26 = load i8, ptr %25, align 1
  br label %18

27:                                               ; preds = %18, %18, %18
  %28 = getelementptr inbounds i8, ptr %14, i64 %21
  %29 = icmp eq i64 %21, 0
  br i1 %29, label %153, label %30

30:                                               ; preds = %27, %36
  %31 = phi ptr [ %38, %36 ], [ %20, %27 ]
  %32 = phi i64 [ %33, %36 ], [ %21, %27 ]
  %33 = add nsw i64 %32, -1
  %34 = getelementptr inbounds i8, ptr %14, i64 %33
  %35 = load i8, ptr %34, align 1
  switch i8 %35, label %39 [
    i8 32, label %36
    i8 9, label %36
  ]

36:                                               ; preds = %30, %30
  %37 = icmp sgt i64 %32, 1
  %38 = getelementptr i8, ptr %31, i64 -1
  br i1 %37, label %30, label %153

39:                                               ; preds = %30
  %40 = getelementptr inbounds i8, ptr %14, i64 %32
  %41 = getelementptr inbounds i8, ptr %14, i64 %33
  switch i8 %13, label %87 [
    i8 35, label %153
    i8 59, label %153
    i8 91, label %42
  ]

42:                                               ; preds = %39
  %43 = icmp eq i8 %35, 93
  br i1 %43, label %44, label %87

44:                                               ; preds = %42
  %45 = getelementptr inbounds i8, ptr %14, i64 1
  %46 = icmp sgt i64 %32, 2
  br i1 %46, label %47, label %53

47:                                               ; preds = %44, %50
  %48 = phi ptr [ %51, %50 ], [ %45, %44 ]
  %49 = load i8, ptr %48, align 1
  switch i8 %49, label %53 [
    i8 32, label %50
    i8 9, label %50
  ]

50:                                               ; preds = %47, %47
  %51 = getelementptr inbounds i8, ptr %48, i64 1
  %52 = icmp ult ptr %51, %41
  br i1 %52, label %47, label %53

53:                                               ; preds = %50, %47, %44
  %54 = phi ptr [ %45, %44 ], [ %48, %47 ], [ %51, %50 ]
  %55 = ptrtoint ptr %54 to i64
  %56 = icmp ugt ptr %41, %54
  br i1 %56, label %57, label %66

57:                                               ; preds = %53
  %58 = sub i64 %55, %11
  %59 = getelementptr i8, ptr %9, i64 %58
  br label %60

60:                                               ; preds = %57, %64
  %61 = phi ptr [ %62, %64 ], [ %41, %57 ]
  %62 = getelementptr inbounds i8, ptr %61, i64 -1
  %63 = load i8, ptr %62, align 1
  switch i8 %63, label %66 [
    i8 32, label %64
    i8 9, label %64
  ]

64:                                               ; preds = %60, %60
  %65 = icmp ugt ptr %62, %54
  br i1 %65, label %60, label %66

66:                                               ; preds = %64, %60, %53
  %67 = phi ptr [ %41, %53 ], [ %61, %60 ], [ %59, %64 ]
  %68 = ptrtoint ptr %67 to i64
  %69 = sub i64 %68, %55
  %70 = add i64 %69, 1
  %71 = tail call noalias ptr @malloc(i64 noundef %70)
  %72 = icmp eq ptr %71, null
  br i1 %72, label %78, label %73

73:                                               ; preds = %66
  %74 = icmp eq ptr %67, %54
  br i1 %74, label %76, label %75

75:                                               ; preds = %73
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %71, ptr nonnull align 1 %54, i64 %69, i1 false)
  br label %76

76:                                               ; preds = %75, %73
  %77 = getelementptr inbounds i8, ptr %71, i64 %69
  store i8 0, ptr %77, align 1
  br label %78

78:                                               ; preds = %66, %76
  %79 = tail call ptr @up_json_obj_find(ptr noundef %2, ptr noundef %71)
  %80 = icmp eq ptr %79, null
  br i1 %80, label %84, label %81

81:                                               ; preds = %78
  %82 = load i8, ptr %79, align 8
  %83 = icmp eq i8 %82, 7
  br i1 %83, label %150, label %84

84:                                               ; preds = %81, %78
  %85 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  tail call void @up_json_obj_set_node(ptr noundef %2, ptr noundef %71, ptr noundef %85)
  %86 = tail call ptr @up_json_obj_find(ptr noundef %2, ptr noundef %71)
  br label %150

87:                                               ; preds = %39, %42
  %88 = icmp sgt i64 %32, 0
  br i1 %88, label %89, label %153

89:                                               ; preds = %87, %95
  %90 = phi ptr [ %96, %95 ], [ %14, %87 ]
  %91 = load i8, ptr %90, align 1
  %92 = icmp eq i8 %91, 61
  br i1 %92, label %93, label %95

93:                                               ; preds = %89
  %94 = icmp ugt ptr %90, %14
  br i1 %94, label %98, label %104

95:                                               ; preds = %89
  %96 = getelementptr inbounds i8, ptr %90, i64 1
  %97 = icmp ult ptr %96, %40
  br i1 %97, label %89, label %153

98:                                               ; preds = %93, %102
  %99 = phi ptr [ %100, %102 ], [ %90, %93 ]
  %100 = getelementptr inbounds i8, ptr %99, i64 -1
  %101 = load i8, ptr %100, align 1
  switch i8 %101, label %104 [
    i8 32, label %102
    i8 9, label %102
  ]

102:                                              ; preds = %98, %98
  %103 = icmp ugt ptr %100, %14
  br i1 %103, label %98, label %104

104:                                              ; preds = %102, %98, %93
  %105 = phi ptr [ %90, %93 ], [ %99, %98 ], [ %14, %102 ]
  %106 = getelementptr inbounds i8, ptr %90, i64 1
  %107 = icmp ult ptr %106, %40
  br i1 %107, label %108, label %115

108:                                              ; preds = %104, %112
  %109 = phi ptr [ %113, %112 ], [ %106, %104 ]
  %110 = phi ptr [ %109, %112 ], [ %90, %104 ]
  %111 = load i8, ptr %109, align 1
  switch i8 %111, label %115 [
    i8 32, label %112
    i8 9, label %112
  ]

112:                                              ; preds = %108, %108
  %113 = getelementptr inbounds i8, ptr %109, i64 1
  %114 = icmp ult ptr %113, %40
  br i1 %114, label %108, label %115

115:                                              ; preds = %112, %108, %104
  %116 = phi ptr [ %90, %104 ], [ %110, %108 ], [ %109, %112 ]
  %117 = phi ptr [ %106, %104 ], [ %109, %108 ], [ %31, %112 ]
  %118 = ptrtoint ptr %105 to i64
  %119 = ptrtoint ptr %14 to i64
  %120 = sub i64 %118, %119
  %121 = add i64 %120, 1
  %122 = tail call noalias ptr @malloc(i64 noundef %121)
  %123 = icmp eq ptr %122, null
  br i1 %123, label %129, label %124

124:                                              ; preds = %115
  %125 = icmp eq ptr %105, %14
  br i1 %125, label %127, label %126

126:                                              ; preds = %124
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %122, ptr nonnull align 1 %14, i64 %120, i1 false)
  br label %127

127:                                              ; preds = %126, %124
  %128 = getelementptr inbounds i8, ptr %122, i64 %120
  store i8 0, ptr %128, align 1
  br label %129

129:                                              ; preds = %115, %127
  %130 = ptrtoint ptr %40 to i64
  %131 = ptrtoint ptr %117 to i64
  %132 = sub i64 %130, %131
  %133 = icmp sgt i64 %132, 1
  br i1 %133, label %134, label %146

134:                                              ; preds = %129
  %135 = load i8, ptr %117, align 1
  switch i8 %135, label %146 [
    i8 34, label %136
    i8 39, label %139
  ]

136:                                              ; preds = %134
  %137 = load i8, ptr %41, align 1
  %138 = icmp eq i8 %137, 34
  br i1 %138, label %142, label %146

139:                                              ; preds = %134
  %140 = load i8, ptr %41, align 1
  %141 = icmp eq i8 %140, 39
  br i1 %141, label %142, label %146

142:                                              ; preds = %139, %136
  %143 = getelementptr inbounds i8, ptr %116, i64 2
  %144 = add nsw i64 %132, -2
  %145 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %143, i64 noundef %144)
  br label %148

146:                                              ; preds = %134, %136, %139, %129
  %147 = tail call fastcc ptr @up_serde_int_infer_scalar(ptr noundef nonnull %117, i64 noundef %132)
  br label %148

148:                                              ; preds = %146, %142
  %149 = phi ptr [ %147, %146 ], [ %145, %142 ]
  tail call void @up_json_obj_set_node(ptr noundef %10, ptr noundef %122, ptr noundef %149)
  br label %150

150:                                              ; preds = %81, %84, %148
  %151 = phi ptr [ %122, %148 ], [ %71, %84 ], [ %71, %81 ]
  %152 = phi ptr [ %10, %148 ], [ %86, %84 ], [ %79, %81 ]
  tail call void @free(ptr noundef %151)
  br label %153

153:                                              ; preds = %36, %95, %150, %27, %87, %39, %39
  %154 = phi ptr [ %10, %39 ], [ %10, %39 ], [ %10, %87 ], [ %10, %27 ], [ %152, %150 ], [ %10, %95 ], [ %10, %36 ]
  %155 = load i8, ptr %28, align 1
  %156 = icmp ne i8 %155, 0
  %157 = zext i1 %156 to i64
  %158 = getelementptr inbounds i8, ptr %28, i64 %157
  %159 = load i8, ptr %158, align 1
  %160 = icmp eq i8 %159, 0
  br i1 %160, label %161, label %7

161:                                              ; preds = %153, %12, %4, %1
  %162 = tail call i64 @up_json_wrap(ptr noundef %2, i8 noundef signext 1)
  ret i64 %162
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_infer_scalar(ptr noundef %0, i64 noundef %1) unnamed_addr {
  %3 = alloca [128 x i8], align 16
  %4 = alloca [128 x i8], align 16
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  switch i64 %1, label %45 [
    i64 0, label %7
    i64 4, label %9
    i64 1, label %14
    i64 5, label %31
  ]

7:                                                ; preds = %2
  %8 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %149

9:                                                ; preds = %2
  %10 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(4) %0, ptr noundef nonnull dereferenceable(4) @.serde_str.41, i64 noundef 4)
  %11 = icmp eq i32 %10, 0
  br i1 %11, label %12, label %19

12:                                               ; preds = %9
  %13 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %149

14:                                               ; preds = %2
  %15 = load i8, ptr %0, align 1
  %16 = icmp eq i8 %15, 126
  br i1 %16, label %17, label %43

17:                                               ; preds = %14
  %18 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %149

19:                                               ; preds = %9
  %20 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(4) %0, ptr noundef nonnull dereferenceable(4) @.serde_str.11, i64 noundef 4)
  %21 = icmp eq i32 %20, 0
  br i1 %21, label %28, label %22

22:                                               ; preds = %19
  %23 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(4) %0, ptr noundef nonnull dereferenceable(4) @.serde_str.42, i64 noundef 4)
  %24 = icmp eq i32 %23, 0
  br i1 %24, label %28, label %25

25:                                               ; preds = %22
  %26 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(4) %0, ptr noundef nonnull dereferenceable(4) @.serde_str.43, i64 noundef 4)
  %27 = icmp eq i32 %26, 0
  br i1 %27, label %28, label %43

28:                                               ; preds = %25, %22, %19
  %29 = tail call ptr @up_json_alloc_node(i8 noundef signext 2)
  %30 = getelementptr inbounds %serde_UpSerdeJNode, ptr %29, i64 0, i32 1
  store i8 1, ptr %30, align 1
  br label %149

31:                                               ; preds = %2
  %32 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(5) %0, ptr noundef nonnull dereferenceable(5) @.serde_str.12, i64 noundef 5)
  %33 = icmp eq i32 %32, 0
  br i1 %33, label %40, label %34

34:                                               ; preds = %31
  %35 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(5) %0, ptr noundef nonnull dereferenceable(5) @.serde_str.44, i64 noundef 5)
  %36 = icmp eq i32 %35, 0
  br i1 %36, label %40, label %37

37:                                               ; preds = %34
  %38 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(5) %0, ptr noundef nonnull dereferenceable(5) @.serde_str.45, i64 noundef 5)
  %39 = icmp eq i32 %38, 0
  br i1 %39, label %40, label %43

40:                                               ; preds = %37, %34, %31
  %41 = tail call ptr @up_json_alloc_node(i8 noundef signext 2)
  %42 = getelementptr inbounds %serde_UpSerdeJNode, ptr %41, i64 0, i32 1
  store i8 0, ptr %42, align 1
  br label %149

43:                                               ; preds = %25, %14, %37
  call void @llvm.lifetime.start.p0(i64 128, ptr nonnull %3)
  call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 16 %3, ptr align 1 %0, i64 %1, i1 false)
  %44 = getelementptr inbounds [128 x i8], ptr %3, i64 0, i64 %1
  store i8 0, ptr %44, align 1
  call void @llvm.lifetime.start.p0(i64 128, ptr nonnull %4)
  br label %50

45:                                               ; preds = %2
  call void @llvm.lifetime.start.p0(i64 128, ptr nonnull %3)
  %46 = icmp ult i64 %1, 128
  br i1 %46, label %47, label %145

47:                                               ; preds = %45
  call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 16 %3, ptr align 1 %0, i64 %1, i1 false)
  %48 = getelementptr inbounds [128 x i8], ptr %3, i64 0, i64 %1
  store i8 0, ptr %48, align 1
  call void @llvm.lifetime.start.p0(i64 128, ptr nonnull %4)
  %49 = icmp eq i64 %1, 0
  br i1 %49, label %141, label %50

50:                                               ; preds = %43, %47
  br label %54

51:                                               ; preds = %63
  %52 = getelementptr inbounds [128 x i8], ptr %4, i64 0, i64 %64
  store i8 0, ptr %52, align 1
  %53 = icmp eq i64 %64, 0
  br i1 %53, label %141, label %67

54:                                               ; preds = %50, %63
  %55 = phi i64 [ %64, %63 ], [ 0, %50 ]
  %56 = phi i64 [ %65, %63 ], [ 0, %50 ]
  %57 = getelementptr inbounds [128 x i8], ptr %3, i64 0, i64 %56
  %58 = load i8, ptr %57, align 1
  %59 = icmp eq i8 %58, 95
  br i1 %59, label %63, label %60

60:                                               ; preds = %54
  %61 = add i64 %55, 1
  %62 = getelementptr inbounds [128 x i8], ptr %4, i64 0, i64 %55
  store i8 %58, ptr %62, align 1
  br label %63

63:                                               ; preds = %54, %60
  %64 = phi i64 [ %61, %60 ], [ %55, %54 ]
  %65 = add nuw nsw i64 %56, 1
  %66 = icmp eq i64 %65, %1
  br i1 %66, label %51, label %54

67:                                               ; preds = %51
  %68 = icmp ugt i64 %64, 2
  %69 = load i8, ptr %4, align 16
  %70 = icmp eq i8 %69, 48
  %71 = select i1 %68, i1 %70, i1 false
  br i1 %71, label %72, label %95

72:                                               ; preds = %67
  %73 = getelementptr inbounds [128 x i8], ptr %4, i64 0, i64 1
  %74 = load i8, ptr %73, align 1
  %75 = and i8 %74, -33
  switch i8 %75, label %101 [
    i8 88, label %78
    i8 79, label %76
    i8 66, label %77
  ]

76:                                               ; preds = %72
  br label %78

77:                                               ; preds = %72
  br label %78

78:                                               ; preds = %72, %76, %77
  %79 = phi i32 [ 2, %77 ], [ 8, %76 ], [ 16, %72 ]
  %80 = getelementptr inbounds i8, ptr %4, i64 2
  %81 = load i8, ptr %80, align 2
  %82 = icmp eq i8 %81, 0
  br i1 %82, label %101, label %83

83:                                               ; preds = %78
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %5)
  store ptr null, ptr %5, align 8
  %84 = call i64 @strtoll(ptr noundef nonnull %80, ptr noundef nonnull %5, i32 noundef %79)
  %85 = load ptr, ptr %5, align 8
  %86 = icmp eq ptr %85, null
  br i1 %86, label %90, label %87

87:                                               ; preds = %83
  %88 = load i8, ptr %85, align 1
  %89 = icmp eq i8 %88, 0
  br i1 %89, label %92, label %90

90:                                               ; preds = %87, %83
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %5)
  %91 = load i8, ptr %4, align 16
  br label %95

92:                                               ; preds = %87
  %93 = call ptr @up_json_alloc_node(i8 noundef signext 3)
  %94 = getelementptr inbounds %serde_UpSerdeJNode, ptr %93, i64 0, i32 2
  store i64 %84, ptr %94, align 8
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %5)
  call void @llvm.lifetime.end.p0(i64 128, ptr nonnull %4)
  br label %147

95:                                               ; preds = %90, %67
  %96 = phi i8 [ %69, %67 ], [ %91, %90 ]
  %97 = freeze i8 %96
  %98 = add i8 %97, -48
  %99 = icmp ult i8 %98, 10
  br i1 %99, label %101, label %100

100:                                              ; preds = %95
  switch i8 %97, label %141 [
    i8 45, label %101
    i8 43, label %101
  ]

101:                                              ; preds = %72, %78, %100, %100, %95
  br label %102

102:                                              ; preds = %101, %113
  %103 = phi i64 [ %114, %113 ], [ 0, %101 ]
  %104 = phi i1 [ false, %113 ], [ true, %101 ]
  br label %106

105:                                              ; preds = %110
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %6)
  store ptr null, ptr %6, align 8
  br i1 %104, label %117, label %129

106:                                              ; preds = %102, %110
  %107 = phi i64 [ %111, %110 ], [ %103, %102 ]
  %108 = getelementptr inbounds [128 x i8], ptr %4, i64 0, i64 %107
  %109 = load i8, ptr %108, align 1
  switch i8 %109, label %110 [
    i8 46, label %113
    i8 101, label %113
    i8 69, label %113
  ]

110:                                              ; preds = %106
  %111 = add nuw i64 %107, 1
  %112 = icmp eq i64 %111, %64
  br i1 %112, label %105, label %106

113:                                              ; preds = %106, %106, %106
  %114 = add nuw i64 %107, 1
  %115 = icmp eq i64 %114, %64
  br i1 %115, label %116, label %102

116:                                              ; preds = %113
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %6)
  store ptr null, ptr %6, align 8
  br label %129

117:                                              ; preds = %105
  %118 = call i64 @strtoll(ptr noundef nonnull %4, ptr noundef nonnull %6, i32 noundef 10)
  %119 = load ptr, ptr %6, align 8
  %120 = icmp eq ptr %119, null
  br i1 %120, label %142, label %121

121:                                              ; preds = %117
  %122 = load i8, ptr %119, align 1
  %123 = icmp eq i8 %122, 0
  %124 = icmp ne ptr %119, %4
  %125 = and i1 %124, %123
  br i1 %125, label %126, label %142

126:                                              ; preds = %121
  %127 = call ptr @up_json_alloc_node(i8 noundef signext 3)
  %128 = getelementptr inbounds %serde_UpSerdeJNode, ptr %127, i64 0, i32 2
  store i64 %118, ptr %128, align 8
  br label %143

129:                                              ; preds = %116, %105
  %130 = call double @strtod(ptr noundef nonnull %4, ptr noundef nonnull %6)
  %131 = load ptr, ptr %6, align 8
  %132 = icmp eq ptr %131, null
  br i1 %132, label %142, label %133

133:                                              ; preds = %129
  %134 = load i8, ptr %131, align 1
  %135 = icmp eq i8 %134, 0
  %136 = icmp ne ptr %131, %4
  %137 = and i1 %136, %135
  br i1 %137, label %138, label %142

138:                                              ; preds = %133
  %139 = call ptr @up_json_alloc_node(i8 noundef signext 4)
  %140 = getelementptr inbounds %serde_UpSerdeJNode, ptr %139, i64 0, i32 3
  store double %130, ptr %140, align 8
  br label %143

141:                                              ; preds = %47, %51, %100
  call void @llvm.lifetime.end.p0(i64 128, ptr nonnull %4)
  br label %145

142:                                              ; preds = %121, %117, %133, %129
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %6)
  call void @llvm.lifetime.end.p0(i64 128, ptr nonnull %4)
  br label %145

143:                                              ; preds = %126, %138
  %144 = phi ptr [ %139, %138 ], [ %127, %126 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %6)
  call void @llvm.lifetime.end.p0(i64 128, ptr nonnull %4)
  br label %147

145:                                              ; preds = %142, %141, %45
  %146 = call fastcc ptr @up_serde_int_jstr_n(ptr noundef %0, i64 noundef %1)
  br label %147

147:                                              ; preds = %143, %92, %145
  %148 = phi ptr [ %146, %145 ], [ %144, %143 ], [ %93, %92 ]
  call void @llvm.lifetime.end.p0(i64 128, ptr nonnull %3)
  br label %149

149:                                              ; preds = %147, %40, %28, %17, %12, %7
  %150 = phi ptr [ %8, %7 ], [ %13, %12 ], [ %18, %17 ], [ %29, %28 ], [ %41, %40 ], [ %148, %147 ]
  ret ptr %150
}

; Function Attrs: nounwind optsize
define internal ptr @up_serde_ini_stringify(i64 noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = tail call ptr @up_json_node_of(i64 noundef %0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = icmp eq ptr %3, null
  br i1 %4, label %15, label %5

5:                                                ; preds = %1
  %6 = load i8, ptr %3, align 8
  %7 = icmp eq i8 %6, 7
  br i1 %7, label %8, label %15

8:                                                ; preds = %5
  %9 = getelementptr inbounds %serde_UpSerdeJNode, ptr %3, i64 0, i32 7
  %10 = load i64, ptr %9, align 8
  %11 = icmp sgt i64 %10, 0
  br i1 %11, label %12, label %43

12:                                               ; preds = %8
  %13 = getelementptr inbounds %serde_UpSerdeJNode, ptr %3, i64 0, i32 6
  %14 = getelementptr inbounds %serde_UpSerdeJNode, ptr %3, i64 0, i32 5
  br label %23

15:                                               ; preds = %5, %1
  %16 = tail call ptr @up_str_copy_scope(ptr noundef nonnull @.serde_str, i64 noundef 0)
  br label %89

17:                                               ; preds = %39
  %18 = icmp sgt i64 %40, 0
  br i1 %18, label %19, label %43

19:                                               ; preds = %17
  %20 = getelementptr inbounds %serde_UpSerdeJNode, ptr %3, i64 0, i32 6
  %21 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %22 = getelementptr inbounds %serde_UpSerdeJNode, ptr %3, i64 0, i32 5
  br label %50

23:                                               ; preds = %12, %39
  %24 = phi i64 [ %10, %12 ], [ %40, %39 ]
  %25 = phi i64 [ 0, %12 ], [ %41, %39 ]
  %26 = load ptr, ptr %13, align 8
  %27 = getelementptr inbounds ptr, ptr %26, i64 %25
  %28 = load ptr, ptr %27, align 8
  %29 = load i8, ptr %28, align 8
  %30 = icmp eq i8 %29, 7
  br i1 %30, label %39, label %31

31:                                               ; preds = %23
  %32 = load ptr, ptr %14, align 8
  %33 = getelementptr inbounds ptr, ptr %32, i64 %25
  %34 = load ptr, ptr %33, align 8
  call fastcc void @up_serde_int_sb_str(ptr noundef nonnull %2, ptr noundef %34)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %2, ptr noundef nonnull @.serde_str.22, i64 noundef 3)
  %35 = load ptr, ptr %13, align 8
  %36 = getelementptr inbounds ptr, ptr %35, i64 %25
  %37 = load ptr, ptr %36, align 8
  call fastcc void @up_serde_int_scalar_to_sb(ptr noundef nonnull %2, ptr noundef %37)
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 10)
  %38 = load i64, ptr %9, align 8
  br label %39

39:                                               ; preds = %23, %31
  %40 = phi i64 [ %24, %23 ], [ %38, %31 ]
  %41 = add nuw nsw i64 %25, 1
  %42 = icmp slt i64 %41, %40
  br i1 %42, label %23, label %17

43:                                               ; preds = %85, %8, %17
  %44 = load ptr, ptr %2, align 8
  %45 = icmp eq ptr %44, null
  %46 = select i1 %45, ptr @.serde_str, ptr %44
  %47 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %48 = load i64, ptr %47, align 8
  %49 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %46, i64 noundef %48)
  tail call void @free(ptr noundef %44)
  br label %89

50:                                               ; preds = %19, %85
  %51 = phi i64 [ 0, %19 ], [ %86, %85 ]
  %52 = load ptr, ptr %20, align 8
  %53 = getelementptr inbounds ptr, ptr %52, i64 %51
  %54 = load ptr, ptr %53, align 8
  %55 = load i8, ptr %54, align 8
  %56 = icmp eq i8 %55, 7
  br i1 %56, label %57, label %85

57:                                               ; preds = %50
  %58 = load i64, ptr %21, align 8
  %59 = icmp eq i64 %58, 0
  br i1 %59, label %61, label %60

60:                                               ; preds = %57
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 10)
  br label %61

61:                                               ; preds = %60, %57
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 91)
  %62 = load ptr, ptr %22, align 8
  %63 = getelementptr inbounds ptr, ptr %62, i64 %51
  %64 = load ptr, ptr %63, align 8
  call fastcc void @up_serde_int_sb_str(ptr noundef nonnull %2, ptr noundef %64)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %2, ptr noundef nonnull @.serde_str.23, i64 noundef 2)
  %65 = load ptr, ptr %20, align 8
  %66 = getelementptr inbounds ptr, ptr %65, i64 %51
  %67 = load ptr, ptr %66, align 8
  %68 = getelementptr inbounds %serde_UpSerdeJNode, ptr %67, i64 0, i32 7
  %69 = load i64, ptr %68, align 8
  %70 = icmp sgt i64 %69, 0
  br i1 %70, label %71, label %85

71:                                               ; preds = %61
  %72 = getelementptr inbounds %serde_UpSerdeJNode, ptr %67, i64 0, i32 5
  %73 = getelementptr inbounds %serde_UpSerdeJNode, ptr %67, i64 0, i32 6
  br label %74

74:                                               ; preds = %71, %74
  %75 = phi i64 [ 0, %71 ], [ %82, %74 ]
  %76 = load ptr, ptr %72, align 8
  %77 = getelementptr inbounds ptr, ptr %76, i64 %75
  %78 = load ptr, ptr %77, align 8
  call fastcc void @up_serde_int_sb_str(ptr noundef nonnull %2, ptr noundef %78)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %2, ptr noundef nonnull @.serde_str.22, i64 noundef 3)
  %79 = load ptr, ptr %73, align 8
  %80 = getelementptr inbounds ptr, ptr %79, i64 %75
  %81 = load ptr, ptr %80, align 8
  call fastcc void @up_serde_int_scalar_to_sb(ptr noundef nonnull %2, ptr noundef %81)
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 10)
  %82 = add nuw nsw i64 %75, 1
  %83 = load i64, ptr %68, align 8
  %84 = icmp slt i64 %82, %83
  br i1 %84, label %74, label %85

85:                                               ; preds = %74, %61, %50
  %86 = add nuw nsw i64 %51, 1
  %87 = load i64, ptr %9, align 8
  %88 = icmp slt i64 %86, %87
  br i1 %88, label %50, label %43

89:                                               ; preds = %43, %15
  %90 = phi ptr [ %16, %15 ], [ %49, %43 ]
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %90
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_xml_parse(ptr noundef %0) unnamed_addr {
  %2 = alloca ptr, align 8
  %3 = icmp eq ptr %0, null
  br i1 %3, label %4, label %7

4:                                                ; preds = %1
  %5 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  %6 = tail call i64 @up_json_wrap(ptr noundef %5, i8 noundef signext 1)
  br label %15

7:                                                ; preds = %1
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %2)
  store ptr %0, ptr %2, align 8
  %8 = call fastcc ptr @up_serde_int_xml_parse_elem(ptr noundef nonnull %2, i32 noundef 0)
  %9 = icmp eq ptr %8, null
  br i1 %9, label %10, label %11

10:                                               ; preds = %7
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.24, i32 noundef 0, i32 noundef 0)
  br label %13

11:                                               ; preds = %7
  %12 = tail call i64 @up_json_wrap(ptr noundef nonnull %8, i8 noundef signext 1)
  br label %13

13:                                               ; preds = %11, %10
  %14 = phi i64 [ %12, %11 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %2)
  br label %15

15:                                               ; preds = %13, %4
  %16 = phi i64 [ %14, %13 ], [ %6, %4 ]
  ret i64 %16
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_xml_parse_elem(ptr nocapture noundef %0, i32 noundef %1) unnamed_addr {
  %3 = alloca ptr, align 8
  %4 = alloca %serde_UpSerdeSB, align 8
  %5 = alloca %serde_UpSerdeSB, align 8
  %6 = icmp sgt i32 %1, 256
  br i1 %6, label %284, label %7

7:                                                ; preds = %2
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3)
  %8 = load ptr, ptr %0, align 8
  store ptr %8, ptr %3, align 8
  br label %9

9:                                                ; preds = %14, %7
  %10 = phi ptr [ %8, %7 ], [ %15, %14 ]
  %11 = load i8, ptr %10, align 1
  switch i8 %11, label %16 [
    i8 32, label %12
    i8 9, label %12
    i8 13, label %12
    i8 10, label %12
  ]

12:                                               ; preds = %9, %9, %9, %9
  %13 = getelementptr inbounds i8, ptr %10, i64 1
  br label %14

14:                                               ; preds = %61, %44, %23, %12, %66, %57, %32
  %15 = phi ptr [ %13, %12 ], [ %33, %32 ], [ %58, %57 ], [ %67, %66 ], [ %24, %23 ], [ %45, %44 ], [ %62, %61 ]
  br label %9

16:                                               ; preds = %9
  store ptr %10, ptr %3, align 8
  %17 = icmp eq i8 %11, 60
  br i1 %17, label %18, label %70

18:                                               ; preds = %16
  %19 = getelementptr inbounds i8, ptr %10, i64 1
  %20 = load i8, ptr %19, align 1
  switch i8 %20, label %68 [
    i8 63, label %21
    i8 33, label %34
  ]

21:                                               ; preds = %18
  %22 = getelementptr inbounds i8, ptr %10, i64 2
  br label %23

23:                                               ; preds = %30, %21
  %24 = phi ptr [ %22, %21 ], [ %31, %30 ]
  store ptr %24, ptr %3, align 8
  %25 = load i8, ptr %24, align 1
  switch i8 %25, label %30 [
    i8 0, label %14
    i8 63, label %26
  ]

26:                                               ; preds = %23
  %27 = getelementptr inbounds i8, ptr %24, i64 1
  %28 = load i8, ptr %27, align 1
  %29 = icmp eq i8 %28, 62
  br i1 %29, label %32, label %30

30:                                               ; preds = %23, %26
  %31 = getelementptr inbounds i8, ptr %24, i64 1
  br label %23

32:                                               ; preds = %26
  %33 = getelementptr inbounds i8, ptr %24, i64 2
  store ptr %33, ptr %3, align 8
  br label %14

34:                                               ; preds = %18
  %35 = getelementptr inbounds i8, ptr %10, i64 2
  %36 = load i8, ptr %35, align 1
  %37 = icmp eq i8 %36, 45
  br i1 %37, label %38, label %59

38:                                               ; preds = %34
  %39 = getelementptr inbounds i8, ptr %10, i64 3
  %40 = load i8, ptr %39, align 1
  %41 = icmp eq i8 %40, 45
  br i1 %41, label %42, label %59

42:                                               ; preds = %38
  %43 = getelementptr inbounds i8, ptr %10, i64 4
  br label %44

44:                                               ; preds = %55, %42
  %45 = phi ptr [ %43, %42 ], [ %56, %55 ]
  store ptr %45, ptr %3, align 8
  %46 = load i8, ptr %45, align 1
  switch i8 %46, label %55 [
    i8 0, label %14
    i8 45, label %47
  ]

47:                                               ; preds = %44
  %48 = getelementptr inbounds i8, ptr %45, i64 1
  %49 = load i8, ptr %48, align 1
  %50 = icmp eq i8 %49, 45
  br i1 %50, label %51, label %55

51:                                               ; preds = %47
  %52 = getelementptr inbounds i8, ptr %45, i64 2
  %53 = load i8, ptr %52, align 1
  %54 = icmp eq i8 %53, 62
  br i1 %54, label %57, label %55

55:                                               ; preds = %47, %44, %51
  %56 = getelementptr inbounds i8, ptr %45, i64 1
  br label %44

57:                                               ; preds = %51
  %58 = getelementptr inbounds i8, ptr %45, i64 3
  store ptr %58, ptr %3, align 8
  br label %14

59:                                               ; preds = %38, %34
  %60 = getelementptr inbounds i8, ptr %10, i64 2
  br label %61

61:                                               ; preds = %64, %59
  %62 = phi ptr [ %60, %59 ], [ %65, %64 ]
  store ptr %62, ptr %3, align 8
  %63 = load i8, ptr %62, align 1
  switch i8 %63, label %64 [
    i8 0, label %14
    i8 62, label %66
  ]

64:                                               ; preds = %61
  %65 = getelementptr inbounds i8, ptr %62, i64 1
  br label %61

66:                                               ; preds = %61
  %67 = getelementptr inbounds i8, ptr %62, i64 1
  store ptr %67, ptr %3, align 8
  br label %14

68:                                               ; preds = %18
  %69 = getelementptr inbounds i8, ptr %10, i64 1
  switch i8 %20, label %71 [
    i8 47, label %70
    i8 0, label %70
  ]

70:                                               ; preds = %16, %68, %68
  store ptr %10, ptr %0, align 8
  br label %282

71:                                               ; preds = %68, %75
  %72 = phi i64 [ %76, %75 ], [ 1, %68 ]
  %73 = getelementptr inbounds i8, ptr %10, i64 %72
  store ptr %73, ptr %3, align 8
  %74 = load i8, ptr %73, align 1
  switch i8 %74, label %75 [
    i8 0, label %77
    i8 32, label %77
    i8 9, label %77
    i8 13, label %77
    i8 10, label %77
    i8 62, label %77
    i8 47, label %77
  ]

75:                                               ; preds = %71
  %76 = add nuw nsw i64 %72, 1
  br label %71

77:                                               ; preds = %71, %71, %71, %71, %71, %71, %71
  %78 = getelementptr inbounds i8, ptr %10, i64 %72
  %79 = add nsw i64 %72, -1
  %80 = tail call noalias ptr @malloc(i64 noundef %72)
  %81 = icmp eq ptr %80, null
  br i1 %81, label %87, label %82

82:                                               ; preds = %77
  %83 = icmp eq i64 %72, 1
  br i1 %83, label %85, label %84

84:                                               ; preds = %82
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %80, ptr nonnull align 1 %69, i64 %79, i1 false)
  br label %85

85:                                               ; preds = %84, %82
  %86 = getelementptr inbounds i8, ptr %80, i64 %79
  store i8 0, ptr %86, align 1
  br label %87

87:                                               ; preds = %77, %85
  %88 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %89 = tail call fastcc ptr @up_serde_int_jstr(ptr noundef %80)
  tail call void @up_json_obj_set_node(ptr noundef %88, ptr noundef nonnull @.serde_str.46, ptr noundef %89)
  %90 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %91 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  %92 = getelementptr inbounds %serde_UpSerdeSB, ptr %4, i64 0, i32 1
  br label %93

93:                                               ; preds = %98, %87
  %94 = phi ptr [ %78, %87 ], [ %99, %98 ]
  %95 = load i8, ptr %94, align 1
  switch i8 %95, label %100 [
    i8 32, label %96
    i8 9, label %96
    i8 13, label %96
    i8 10, label %96
  ]

96:                                               ; preds = %93, %93, %93, %93
  %97 = getelementptr inbounds i8, ptr %94, i64 1
  br label %98

98:                                               ; preds = %96, %158
  %99 = phi ptr [ %97, %96 ], [ %159, %158 ]
  br label %93

100:                                              ; preds = %93
  store ptr %94, ptr %3, align 8
  switch i8 %95, label %105 [
    i8 0, label %165
    i8 62, label %165
    i8 47, label %101
  ]

101:                                              ; preds = %100
  %102 = getelementptr inbounds i8, ptr %94, i64 1
  %103 = load i8, ptr %102, align 1
  %104 = icmp eq i8 %103, 62
  br i1 %104, label %106, label %105

105:                                              ; preds = %100, %101
  br label %107

106:                                              ; preds = %101
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %5)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %5, i8 0, i64 24, i1 false)
  br label %166

107:                                              ; preds = %105, %110
  %108 = phi ptr [ %111, %110 ], [ %94, %105 ]
  %109 = load i8, ptr %108, align 1
  switch i8 %109, label %110 [
    i8 0, label %112
    i8 61, label %112
    i8 32, label %112
    i8 9, label %112
    i8 62, label %112
    i8 47, label %112
  ]

110:                                              ; preds = %107
  %111 = getelementptr inbounds i8, ptr %108, i64 1
  br label %107

112:                                              ; preds = %107, %107, %107, %107, %107, %107
  store ptr %108, ptr %3, align 8
  %113 = ptrtoint ptr %108 to i64
  %114 = ptrtoint ptr %94 to i64
  %115 = sub i64 %113, %114
  %116 = add i64 %115, 1
  %117 = tail call noalias ptr @malloc(i64 noundef %116)
  %118 = icmp eq ptr %117, null
  br i1 %118, label %124, label %119

119:                                              ; preds = %112
  %120 = icmp eq ptr %108, %94
  br i1 %120, label %122, label %121

121:                                              ; preds = %119
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %117, ptr nonnull align 1 %94, i64 %115, i1 false)
  br label %122

122:                                              ; preds = %121, %119
  %123 = getelementptr inbounds i8, ptr %117, i64 %115
  store i8 0, ptr %123, align 1
  br label %124

124:                                              ; preds = %112, %122
  br label %125

125:                                              ; preds = %124, %128
  %126 = phi ptr [ %129, %128 ], [ %108, %124 ]
  %127 = load i8, ptr %126, align 1
  switch i8 %127, label %130 [
    i8 32, label %128
    i8 9, label %128
    i8 13, label %128
    i8 10, label %128
  ]

128:                                              ; preds = %125, %125, %125, %125
  %129 = getelementptr inbounds i8, ptr %126, i64 1
  br label %125

130:                                              ; preds = %125
  store ptr %126, ptr %3, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %4)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %4, i8 0, i64 24, i1 false)
  %131 = icmp eq i8 %127, 61
  br i1 %131, label %132, label %158

132:                                              ; preds = %130
  %133 = getelementptr inbounds i8, ptr %126, i64 1
  store ptr %133, ptr %3, align 8
  br label %134

134:                                              ; preds = %137, %132
  %135 = phi ptr [ %133, %132 ], [ %138, %137 ]
  %136 = load i8, ptr %135, align 1
  switch i8 %136, label %139 [
    i8 32, label %137
    i8 9, label %137
    i8 13, label %137
    i8 10, label %137
  ]

137:                                              ; preds = %134, %134, %134, %134
  %138 = getelementptr inbounds i8, ptr %135, i64 1
  br label %134

139:                                              ; preds = %134
  store ptr %135, ptr %3, align 8
  %140 = load i8, ptr %135, align 1
  switch i8 %140, label %158 [
    i8 34, label %141
    i8 39, label %141
  ]

141:                                              ; preds = %139, %139
  %142 = getelementptr inbounds i8, ptr %135, i64 1
  store ptr %142, ptr %3, align 8
  %143 = load i8, ptr %135, align 1
  br label %144

144:                                              ; preds = %144, %141
  %145 = phi ptr [ %150, %144 ], [ %142, %141 ]
  %146 = load i8, ptr %145, align 1
  %147 = icmp eq i8 %146, 0
  %148 = icmp eq i8 %146, %143
  %149 = select i1 %147, i1 true, i1 %148
  %150 = getelementptr inbounds i8, ptr %145, i64 1
  br i1 %149, label %151, label %144

151:                                              ; preds = %144
  store ptr %145, ptr %3, align 8
  %152 = ptrtoint ptr %145 to i64
  %153 = ptrtoint ptr %142 to i64
  %154 = sub i64 %152, %153
  call fastcc void @up_enc_int_html_unesc_sb(ptr noundef nonnull %4, ptr noundef nonnull %142, i64 noundef %154)
  %155 = load i8, ptr %145, align 1
  %156 = icmp eq i8 %155, %143
  br i1 %156, label %157, label %158

157:                                              ; preds = %151
  store ptr %150, ptr %3, align 8
  br label %158

158:                                              ; preds = %151, %157, %139, %130
  %159 = phi ptr [ %145, %151 ], [ %150, %157 ], [ %135, %139 ], [ %126, %130 ]
  %160 = load ptr, ptr %4, align 8
  %161 = icmp eq ptr %160, null
  %162 = select i1 %161, ptr @.serde_str, ptr %160
  %163 = load i64, ptr %92, align 8
  %164 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %162, i64 noundef %163)
  tail call void @up_json_obj_set_node(ptr noundef %90, ptr noundef %117, ptr noundef %164)
  tail call void @free(ptr noundef %117)
  tail call void @free(ptr noundef %160)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %4)
  br label %98

165:                                              ; preds = %100, %100
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %5)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %5, i8 0, i64 24, i1 false)
  switch i8 %95, label %260 [
    i8 47, label %166
    i8 62, label %172
  ]

166:                                              ; preds = %165, %106
  %167 = getelementptr inbounds i8, ptr %94, i64 1
  %168 = load i8, ptr %167, align 1
  %169 = icmp eq i8 %168, 62
  br i1 %169, label %170, label %260

170:                                              ; preds = %166
  %171 = getelementptr inbounds i8, ptr %94, i64 2
  store ptr %171, ptr %3, align 8
  br label %260

172:                                              ; preds = %165
  %173 = getelementptr inbounds i8, ptr %94, i64 1
  store ptr %173, ptr %3, align 8
  %174 = add nsw i32 %1, 1
  br label %175

175:                                              ; preds = %257, %172
  %176 = phi ptr [ %173, %172 ], [ %258, %257 ]
  %177 = load i8, ptr %176, align 1
  switch i8 %177, label %246 [
    i8 0, label %260
    i8 60, label %178
  ]

178:                                              ; preds = %175
  %179 = getelementptr inbounds i8, ptr %176, i64 1
  %180 = load i8, ptr %179, align 1
  switch i8 %180, label %241 [
    i8 47, label %181
    i8 33, label %190
  ]

181:                                              ; preds = %178
  %182 = getelementptr inbounds i8, ptr %176, i64 2
  br label %183

183:                                              ; preds = %186, %181
  %184 = phi ptr [ %182, %181 ], [ %187, %186 ]
  %185 = load i8, ptr %184, align 1
  switch i8 %185, label %186 [
    i8 62, label %188
    i8 0, label %259
  ]

186:                                              ; preds = %183
  %187 = getelementptr inbounds i8, ptr %184, i64 1
  br label %183

188:                                              ; preds = %183
  %189 = getelementptr inbounds i8, ptr %184, i64 1
  store ptr %189, ptr %3, align 8
  br label %260

190:                                              ; preds = %178
  %191 = getelementptr inbounds i8, ptr %176, i64 2
  %192 = load i8, ptr %191, align 1
  %193 = icmp eq i8 %192, 45
  br i1 %193, label %194, label %215

194:                                              ; preds = %190
  %195 = getelementptr inbounds i8, ptr %176, i64 3
  %196 = load i8, ptr %195, align 1
  %197 = icmp eq i8 %196, 45
  br i1 %197, label %198, label %215

198:                                              ; preds = %194
  %199 = getelementptr inbounds i8, ptr %176, i64 4
  br label %200

200:                                              ; preds = %211, %198
  %201 = phi ptr [ %199, %198 ], [ %212, %211 ]
  %202 = load i8, ptr %201, align 1
  switch i8 %202, label %211 [
    i8 0, label %256
    i8 45, label %203
  ]

203:                                              ; preds = %200
  %204 = getelementptr inbounds i8, ptr %201, i64 1
  %205 = load i8, ptr %204, align 1
  %206 = icmp eq i8 %205, 45
  br i1 %206, label %207, label %211

207:                                              ; preds = %203
  %208 = getelementptr inbounds i8, ptr %201, i64 2
  %209 = load i8, ptr %208, align 1
  %210 = icmp eq i8 %209, 62
  br i1 %210, label %213, label %211

211:                                              ; preds = %203, %200, %207
  %212 = getelementptr inbounds i8, ptr %201, i64 1
  br label %200

213:                                              ; preds = %207
  %214 = getelementptr inbounds i8, ptr %201, i64 3
  store ptr %214, ptr %3, align 8
  br label %257

215:                                              ; preds = %190, %194
  %216 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(9) %176, ptr noundef nonnull dereferenceable(9) @.serde_str.47, i64 noundef 9)
  %217 = icmp eq i32 %216, 0
  br i1 %217, label %218, label %241

218:                                              ; preds = %215
  %219 = getelementptr inbounds i8, ptr %176, i64 9
  br label %220

220:                                              ; preds = %231, %218
  %221 = phi ptr [ %219, %218 ], [ %232, %231 ]
  %222 = load i8, ptr %221, align 1
  switch i8 %222, label %231 [
    i8 0, label %233
    i8 93, label %223
  ]

223:                                              ; preds = %220
  %224 = getelementptr inbounds i8, ptr %221, i64 1
  %225 = load i8, ptr %224, align 1
  %226 = icmp eq i8 %225, 93
  br i1 %226, label %227, label %231

227:                                              ; preds = %223
  %228 = getelementptr inbounds i8, ptr %221, i64 2
  %229 = load i8, ptr %228, align 1
  %230 = icmp eq i8 %229, 62
  br i1 %230, label %233, label %231

231:                                              ; preds = %223, %220, %227
  %232 = getelementptr inbounds i8, ptr %221, i64 1
  br label %220

233:                                              ; preds = %220, %227
  store ptr %221, ptr %3, align 8
  %234 = ptrtoint ptr %221 to i64
  %235 = ptrtoint ptr %219 to i64
  %236 = sub i64 %234, %235
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %5, ptr noundef nonnull %219, i64 noundef %236)
  %237 = load i8, ptr %221, align 1
  %238 = icmp eq i8 %237, 0
  br i1 %238, label %257, label %239

239:                                              ; preds = %233
  %240 = getelementptr inbounds i8, ptr %221, i64 3
  store ptr %240, ptr %3, align 8
  br label %257

241:                                              ; preds = %178, %215
  %242 = call fastcc ptr @up_serde_int_xml_parse_elem(ptr noundef nonnull %3, i32 noundef %174)
  %243 = icmp eq ptr %242, null
  br i1 %243, label %260, label %244

244:                                              ; preds = %241
  tail call void @up_json_arr_append(ptr noundef %91, ptr noundef nonnull %242)
  %245 = load ptr, ptr %3, align 8
  br label %257

246:                                              ; preds = %175, %249
  %247 = phi i8 [ %251, %249 ], [ %177, %175 ]
  %248 = phi ptr [ %250, %249 ], [ %176, %175 ]
  switch i8 %247, label %249 [
    i8 0, label %252
    i8 60, label %252
  ]

249:                                              ; preds = %246
  %250 = getelementptr inbounds i8, ptr %248, i64 1
  %251 = load i8, ptr %250, align 1
  br label %246

252:                                              ; preds = %246, %246
  store ptr %248, ptr %3, align 8
  %253 = ptrtoint ptr %248 to i64
  %254 = ptrtoint ptr %176 to i64
  %255 = sub i64 %253, %254
  call fastcc void @up_enc_int_html_unesc_sb(ptr noundef nonnull %5, ptr noundef nonnull %176, i64 noundef %255)
  br label %257

256:                                              ; preds = %200
  store ptr %201, ptr %3, align 8
  br label %257

257:                                              ; preds = %256, %244, %233, %239, %213, %252
  %258 = phi ptr [ %201, %256 ], [ %245, %244 ], [ %221, %233 ], [ %240, %239 ], [ %214, %213 ], [ %248, %252 ]
  br label %175

259:                                              ; preds = %183
  store ptr %184, ptr %3, align 8
  br label %260

260:                                              ; preds = %241, %175, %259, %165, %166, %188, %170
  %261 = load ptr, ptr %5, align 8
  %262 = icmp eq ptr %261, null
  %263 = select i1 %262, ptr @.serde_str, ptr %261
  %264 = getelementptr inbounds %serde_UpSerdeSB, ptr %5, i64 0, i32 1
  %265 = load i64, ptr %264, align 8
  %266 = getelementptr inbounds %serde_UpSerdeJNode, ptr %91, i64 0, i32 7
  %267 = load i64, ptr %266, align 8
  %268 = icmp sgt i64 %267, 0
  br i1 %268, label %269, label %278

269:                                              ; preds = %260
  %270 = icmp eq i64 %265, 0
  br i1 %270, label %278, label %271

271:                                              ; preds = %269, %275
  %272 = phi i64 [ %276, %275 ], [ 0, %269 ]
  %273 = getelementptr inbounds i8, ptr %263, i64 %272
  %274 = load i8, ptr %273, align 1
  switch i8 %274, label %278 [
    i8 32, label %275
    i8 9, label %275
    i8 13, label %275
    i8 10, label %275
  ]

275:                                              ; preds = %271, %271, %271, %271
  %276 = add nuw i64 %272, 1
  %277 = icmp eq i64 %276, %265
  br i1 %277, label %278, label %271

278:                                              ; preds = %271, %275, %269, %260
  %279 = phi i64 [ %265, %260 ], [ 0, %269 ], [ %265, %271 ], [ 0, %275 ]
  tail call void @up_json_obj_set_node(ptr noundef %88, ptr noundef nonnull @.serde_str.48, ptr noundef %90)
  %280 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %263, i64 noundef %279)
  tail call void @up_json_obj_set_node(ptr noundef %88, ptr noundef nonnull @.serde_str.49, ptr noundef %280)
  tail call void @up_json_obj_set_node(ptr noundef %88, ptr noundef nonnull @.serde_str.50, ptr noundef %91)
  tail call void @free(ptr noundef %80)
  tail call void @free(ptr noundef %261)
  %281 = load ptr, ptr %3, align 8
  store ptr %281, ptr %0, align 8
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %5)
  br label %282

282:                                              ; preds = %278, %70
  %283 = phi ptr [ null, %70 ], [ %88, %278 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3)
  br label %284

284:                                              ; preds = %2, %282
  %285 = phi ptr [ %283, %282 ], [ null, %2 ]
  ret ptr %285
}

; Function Attrs: nounwind optsize
define internal ptr @up_serde_xml_stringify(i64 noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = tail call ptr @up_json_node_of(i64 noundef %0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  call fastcc void @up_serde_int_xml_write(ptr noundef nonnull %2, ptr noundef %3)
  %4 = load ptr, ptr %2, align 8
  %5 = icmp eq ptr %4, null
  %6 = select i1 %5, ptr @.serde_str, ptr %4
  %7 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %8 = load i64, ptr %7, align 8
  %9 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %6, i64 noundef %8)
  tail call void @free(ptr noundef %4)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %9
}

@up_g_serde_enc_depth = internal thread_local global i32 0, align 4

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_xml_write(ptr nocapture noundef %0, ptr noundef %1) unnamed_addr {
  %3 = alloca %serde_UpSerdeSB, align 8
  %_sd_d0 = load i32, ptr @up_g_serde_enc_depth, align 4
  %_sd_ov = icmp sge i32 %_sd_d0, 128
  br i1 %_sd_ov, label %_sd_bail, label %_sd_go

_sd_bail:
  ret void

_sd_go:
  %_sd_d1 = add nsw i32 %_sd_d0, 1
  store i32 %_sd_d1, ptr @up_g_serde_enc_depth, align 4
  %4 = icmp eq ptr %1, null
  br i1 %4, label %95, label %5

5:                                                ; preds = %2
  %6 = load i8, ptr %1, align 8
  %7 = icmp eq i8 %6, 7
  br i1 %7, label %8, label %95

8:                                                ; preds = %5
  %9 = tail call ptr @up_json_obj_find(ptr noundef nonnull %1, ptr noundef nonnull @.serde_str.46)
  %10 = icmp eq ptr %9, null
  br i1 %10, label %95, label %11

11:                                               ; preds = %8
  %12 = load i8, ptr %9, align 8
  %13 = icmp eq i8 %12, 5
  br i1 %13, label %14, label %95

14:                                               ; preds = %11
  %15 = getelementptr inbounds %serde_UpSerdeJNode, ptr %9, i64 0, i32 4
  %16 = load ptr, ptr %15, align 8
  %17 = icmp eq ptr %16, null
  br i1 %17, label %95, label %18

18:                                               ; preds = %14
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 60)
  %19 = load ptr, ptr %15, align 8
  tail call fastcc void @up_serde_int_sb_str(ptr noundef %0, ptr noundef %19)
  %20 = tail call ptr @up_json_obj_find(ptr noundef nonnull %1, ptr noundef nonnull @.serde_str.48)
  %21 = icmp eq ptr %20, null
  br i1 %21, label %46, label %22

22:                                               ; preds = %18
  %23 = load i8, ptr %20, align 8
  %24 = icmp eq i8 %23, 7
  br i1 %24, label %25, label %46

25:                                               ; preds = %22
  %26 = getelementptr inbounds %serde_UpSerdeJNode, ptr %20, i64 0, i32 7
  %27 = load i64, ptr %26, align 8
  %28 = icmp sgt i64 %27, 0
  br i1 %28, label %29, label %46

29:                                               ; preds = %25
  %30 = getelementptr inbounds %serde_UpSerdeJNode, ptr %20, i64 0, i32 5
  %31 = getelementptr inbounds %serde_UpSerdeJNode, ptr %20, i64 0, i32 6
  br label %32

32:                                               ; preds = %29, %32
  %33 = phi i64 [ 0, %29 ], [ %43, %32 ]
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 32)
  %34 = load ptr, ptr %30, align 8
  %35 = getelementptr inbounds ptr, ptr %34, i64 %33
  %36 = load ptr, ptr %35, align 8
  tail call fastcc void @up_serde_int_sb_str(ptr noundef %0, ptr noundef %36)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.51, i64 noundef 2)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  %37 = load ptr, ptr %31, align 8
  %38 = getelementptr inbounds ptr, ptr %37, i64 %33
  %39 = load ptr, ptr %38, align 8
  call fastcc void @up_serde_int_scalar_to_sb(ptr noundef nonnull %3, ptr noundef %39)
  %40 = load ptr, ptr %3, align 8
  %41 = icmp eq ptr %40, null
  %42 = select i1 %41, ptr @.serde_str, ptr %40
  tail call fastcc void @up_serde_int_xml_esc(ptr noundef %0, ptr noundef nonnull %42)
  tail call void @free(ptr noundef %40)
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 34)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  %43 = add nuw nsw i64 %33, 1
  %44 = load i64, ptr %26, align 8
  %45 = icmp slt i64 %43, %44
  br i1 %45, label %32, label %46

46:                                               ; preds = %32, %25, %22, %18
  %47 = tail call ptr @up_json_obj_find(ptr noundef nonnull %1, ptr noundef nonnull @.serde_str.49)
  %48 = tail call ptr @up_json_obj_find(ptr noundef nonnull %1, ptr noundef nonnull @.serde_str.50)
  %49 = icmp eq ptr %47, null
  br i1 %49, label %60, label %50

50:                                               ; preds = %46
  %51 = load i8, ptr %47, align 8
  %52 = icmp eq i8 %51, 5
  br i1 %52, label %53, label %60

53:                                               ; preds = %50
  %54 = getelementptr inbounds %serde_UpSerdeJNode, ptr %47, i64 0, i32 4
  %55 = load ptr, ptr %54, align 8
  %56 = icmp eq ptr %55, null
  br i1 %56, label %60, label %57

57:                                               ; preds = %53
  %58 = load i8, ptr %55, align 1
  %59 = icmp ne i8 %58, 0
  br label %60

60:                                               ; preds = %57, %53, %50, %46
  %61 = phi i1 [ false, %53 ], [ false, %50 ], [ false, %46 ], [ %59, %57 ]
  %62 = icmp eq ptr %48, null
  br i1 %62, label %70, label %63

63:                                               ; preds = %60
  %64 = load i8, ptr %48, align 8
  %65 = icmp eq i8 %64, 6
  br i1 %65, label %66, label %70

66:                                               ; preds = %63
  %67 = getelementptr inbounds %serde_UpSerdeJNode, ptr %48, i64 0, i32 7
  %68 = load i64, ptr %67, align 8
  %69 = icmp sgt i64 %68, 0
  br label %70

70:                                               ; preds = %66, %63, %60
  %71 = phi i1 [ false, %63 ], [ false, %60 ], [ %69, %66 ]
  %72 = select i1 %61, i1 true, i1 %71
  br i1 %72, label %74, label %73

73:                                               ; preds = %70
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.52, i64 noundef 2)
  br label %95

74:                                               ; preds = %70
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 62)
  br i1 %61, label %75, label %78

75:                                               ; preds = %74
  %76 = getelementptr inbounds %serde_UpSerdeJNode, ptr %47, i64 0, i32 4
  %77 = load ptr, ptr %76, align 8
  tail call fastcc void @up_serde_int_xml_esc(ptr noundef %0, ptr noundef %77)
  br label %78

78:                                               ; preds = %75, %74
  br i1 %71, label %79, label %93

79:                                               ; preds = %78
  %80 = getelementptr inbounds %serde_UpSerdeJNode, ptr %48, i64 0, i32 7
  %81 = load i64, ptr %80, align 8
  %82 = icmp sgt i64 %81, 0
  br i1 %82, label %83, label %93

83:                                               ; preds = %79
  %84 = getelementptr inbounds %serde_UpSerdeJNode, ptr %48, i64 0, i32 6
  br label %85

85:                                               ; preds = %83, %85
  %86 = phi i64 [ 0, %83 ], [ %90, %85 ]
  %87 = load ptr, ptr %84, align 8
  %88 = getelementptr inbounds ptr, ptr %87, i64 %86
  %89 = load ptr, ptr %88, align 8
  tail call fastcc void @up_serde_int_xml_write(ptr noundef %0, ptr noundef %89)
  %90 = add nuw nsw i64 %86, 1
  %91 = load i64, ptr %80, align 8
  %92 = icmp slt i64 %90, %91
  br i1 %92, label %85, label %93

93:                                               ; preds = %85, %79, %78
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.53, i64 noundef 2)
  %94 = load ptr, ptr %15, align 8
  tail call fastcc void @up_serde_int_sb_str(ptr noundef %0, ptr noundef %94)
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 62)
  br label %95

95:                                               ; preds = %14, %11, %8, %93, %73, %2, %5
  store i32 %_sd_d0, ptr @up_g_serde_enc_depth, align 4
  ret void
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_toml_parse(ptr noundef %0) unnamed_addr {
  %2 = alloca ptr, align 8
  %3 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %4 = icmp eq ptr %0, null
  br i1 %4, label %5, label %7

5:                                                ; preds = %1
  %6 = tail call i64 @up_json_wrap(ptr noundef %3, i8 noundef signext 1)
  br label %122

7:                                                ; preds = %1
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %2)
  store ptr %0, ptr %2, align 8
  %8 = load i8, ptr %0, align 1
  %9 = icmp eq i8 %8, 0
  br i1 %9, label %120, label %10

10:                                               ; preds = %7, %116
  %11 = phi ptr [ %108, %116 ], [ %3, %7 ]
  call fastcc void @up_serde_int_toml_skip_ws(ptr noundef nonnull %2, i32 noundef 1)
  %12 = load ptr, ptr %2, align 8
  %13 = load i8, ptr %12, align 1
  switch i8 %13, label %63 [
    i8 0, label %120
    i8 91, label %14
  ]

14:                                               ; preds = %10
  %15 = getelementptr inbounds i8, ptr %12, i64 1
  %16 = load i8, ptr %15, align 1
  %17 = icmp eq i8 %16, 91
  br i1 %17, label %18, label %43

18:                                               ; preds = %14
  %19 = getelementptr inbounds i8, ptr %12, i64 2
  store ptr %19, ptr %2, align 8
  %20 = call fastcc ptr @up_serde_int_toml_nav(ptr noundef %3, ptr noundef nonnull %2, i32 noundef 1)
  %21 = load ptr, ptr %2, align 8
  br label %22

22:                                               ; preds = %25, %18
  %23 = phi ptr [ %21, %18 ], [ %26, %25 ]
  %24 = load i8, ptr %23, align 1
  switch i8 %24, label %33 [
    i8 32, label %25
    i8 9, label %25
    i8 35, label %27
  ]

25:                                               ; preds = %22, %22
  %26 = getelementptr inbounds i8, ptr %23, i64 1
  br label %22

27:                                               ; preds = %22, %30
  %28 = phi i8 [ %32, %30 ], [ %24, %22 ]
  %29 = phi ptr [ %31, %30 ], [ %23, %22 ]
  switch i8 %28, label %30 [
    i8 0, label %33
    i8 10, label %33
  ]

30:                                               ; preds = %27
  %31 = getelementptr inbounds i8, ptr %29, i64 1
  %32 = load i8, ptr %31, align 1
  br label %27

33:                                               ; preds = %22, %27, %27
  %34 = phi ptr [ %29, %27 ], [ %29, %27 ], [ %23, %22 ]
  store ptr %34, ptr %2, align 8
  %35 = load i8, ptr %34, align 1
  %36 = icmp eq i8 %35, 93
  br i1 %36, label %37, label %106

37:                                               ; preds = %33
  %38 = getelementptr inbounds i8, ptr %34, i64 1
  %39 = load i8, ptr %38, align 1
  %40 = icmp eq i8 %39, 93
  br i1 %40, label %41, label %106

41:                                               ; preds = %37
  %42 = getelementptr inbounds i8, ptr %34, i64 2
  store ptr %42, ptr %2, align 8
  br label %106

43:                                               ; preds = %14
  store ptr %15, ptr %2, align 8
  %44 = call fastcc ptr @up_serde_int_toml_nav(ptr noundef %3, ptr noundef nonnull %2, i32 noundef 0)
  %45 = load ptr, ptr %2, align 8
  br label %46

46:                                               ; preds = %49, %43
  %47 = phi ptr [ %45, %43 ], [ %50, %49 ]
  %48 = load i8, ptr %47, align 1
  switch i8 %48, label %57 [
    i8 32, label %49
    i8 9, label %49
    i8 35, label %51
  ]

49:                                               ; preds = %46, %46
  %50 = getelementptr inbounds i8, ptr %47, i64 1
  br label %46

51:                                               ; preds = %46, %54
  %52 = phi i8 [ %56, %54 ], [ %48, %46 ]
  %53 = phi ptr [ %55, %54 ], [ %47, %46 ]
  switch i8 %52, label %54 [
    i8 0, label %57
    i8 10, label %57
  ]

54:                                               ; preds = %51
  %55 = getelementptr inbounds i8, ptr %53, i64 1
  %56 = load i8, ptr %55, align 1
  br label %51

57:                                               ; preds = %46, %51, %51
  %58 = phi ptr [ %53, %51 ], [ %53, %51 ], [ %47, %46 ]
  store ptr %58, ptr %2, align 8
  %59 = load i8, ptr %58, align 1
  %60 = icmp eq i8 %59, 93
  br i1 %60, label %61, label %106

61:                                               ; preds = %57
  %62 = getelementptr inbounds i8, ptr %58, i64 1
  store ptr %62, ptr %2, align 8
  br label %106

63:                                               ; preds = %10, %91
  %64 = phi ptr [ %92, %91 ], [ %11, %10 ]
  %65 = call fastcc ptr @up_serde_int_toml_parse_key_part(ptr noundef nonnull %2)
  %66 = load ptr, ptr %2, align 8
  br label %67

67:                                               ; preds = %70, %63
  %68 = phi ptr [ %66, %63 ], [ %71, %70 ]
  %69 = load i8, ptr %68, align 1
  switch i8 %69, label %78 [
    i8 32, label %70
    i8 9, label %70
    i8 35, label %72
  ]

70:                                               ; preds = %67, %67
  %71 = getelementptr inbounds i8, ptr %68, i64 1
  br label %67

72:                                               ; preds = %67, %75
  %73 = phi i8 [ %77, %75 ], [ %69, %67 ]
  %74 = phi ptr [ %76, %75 ], [ %68, %67 ]
  switch i8 %73, label %75 [
    i8 0, label %78
    i8 10, label %78
  ]

75:                                               ; preds = %72
  %76 = getelementptr inbounds i8, ptr %74, i64 1
  %77 = load i8, ptr %76, align 1
  br label %72

78:                                               ; preds = %67, %72, %72
  %79 = phi ptr [ %74, %72 ], [ %74, %72 ], [ %68, %67 ]
  store ptr %79, ptr %2, align 8
  %80 = load i8, ptr %79, align 1
  switch i8 %80, label %97 [
    i8 46, label %81
    i8 61, label %93
  ]

81:                                               ; preds = %78
  %82 = getelementptr inbounds i8, ptr %79, i64 1
  store ptr %82, ptr %2, align 8
  %83 = tail call ptr @up_json_obj_find(ptr noundef %64, ptr noundef %65)
  %84 = icmp eq ptr %83, null
  br i1 %84, label %88, label %85

85:                                               ; preds = %81
  %86 = load i8, ptr %83, align 8
  %87 = icmp eq i8 %86, 7
  br i1 %87, label %91, label %88

88:                                               ; preds = %85, %81
  %89 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  tail call void @up_json_obj_set_node(ptr noundef %64, ptr noundef %65, ptr noundef %89)
  %90 = tail call ptr @up_json_obj_find(ptr noundef %64, ptr noundef %65)
  br label %91

91:                                               ; preds = %88, %85
  %92 = phi ptr [ %90, %88 ], [ %83, %85 ]
  tail call void @free(ptr noundef %65)
  br label %63

93:                                               ; preds = %78
  %94 = getelementptr inbounds i8, ptr %79, i64 1
  store ptr %94, ptr %2, align 8
  %95 = call fastcc ptr @up_serde_int_toml_parse_val(ptr noundef nonnull %2, i32 noundef 0)
  tail call void @up_json_obj_set_node(ptr noundef %64, ptr noundef %65, ptr noundef %95)
  %96 = load ptr, ptr %2, align 8
  br label %104

97:                                               ; preds = %78, %100
  %98 = phi i8 [ %102, %100 ], [ %80, %78 ]
  %99 = phi ptr [ %101, %100 ], [ %79, %78 ]
  switch i8 %98, label %100 [
    i8 0, label %103
    i8 10, label %103
  ]

100:                                              ; preds = %97
  %101 = getelementptr inbounds i8, ptr %99, i64 1
  %102 = load i8, ptr %101, align 1
  br label %97

103:                                              ; preds = %97, %97
  store ptr %99, ptr %2, align 8
  br label %104

104:                                              ; preds = %103, %93
  %105 = phi ptr [ %99, %103 ], [ %96, %93 ]
  tail call void @free(ptr noundef %65)
  br label %106

106:                                              ; preds = %104, %61, %57, %33, %37, %41
  %107 = phi ptr [ %42, %41 ], [ %34, %37 ], [ %34, %33 ], [ %62, %61 ], [ %58, %57 ], [ %105, %104 ]
  %108 = phi ptr [ %20, %41 ], [ %20, %37 ], [ %20, %33 ], [ %44, %61 ], [ %44, %57 ], [ %11, %104 ]
  br label %109

109:                                              ; preds = %112, %106
  %110 = phi ptr [ %113, %112 ], [ %107, %106 ]
  %111 = load i8, ptr %110, align 1
  switch i8 %111, label %112 [
    i8 10, label %114
    i8 0, label %116
  ]

112:                                              ; preds = %109
  %113 = getelementptr inbounds i8, ptr %110, i64 1
  br label %109

114:                                              ; preds = %109
  %115 = getelementptr inbounds i8, ptr %110, i64 1
  br label %116

116:                                              ; preds = %109, %114
  %117 = phi ptr [ %115, %114 ], [ %110, %109 ]
  store ptr %117, ptr %2, align 8
  %118 = load i8, ptr %117, align 1
  %119 = icmp eq i8 %118, 0
  br i1 %119, label %120, label %10

120:                                              ; preds = %116, %10, %7
  %121 = tail call i64 @up_json_wrap(ptr noundef %3, i8 noundef signext 1)
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %2)
  br label %122

122:                                              ; preds = %120, %5
  %123 = phi i64 [ %121, %120 ], [ %6, %5 ]
  ret i64 %123
}

; Function Attrs: nofree norecurse nosync nounwind optsize memory(read, argmem: readwrite, inaccessiblemem: none)
define internal fastcc void @up_serde_int_toml_skip_ws(ptr nocapture noundef %0, i32 noundef %1) unnamed_addr {
  %3 = load ptr, ptr %0, align 8
  %4 = icmp ne i32 %1, 0
  br label %5

5:                                                ; preds = %10, %2
  %6 = phi ptr [ %3, %2 ], [ %12, %10 ]
  %7 = load i8, ptr %6, align 1
  switch i8 %7, label %8 [
    i8 32, label %10
    i8 9, label %10
  ]

8:                                                ; preds = %5
  br i1 %4, label %9, label %13

9:                                                ; preds = %8
  switch i8 %7, label %26 [
    i8 13, label %10
    i8 10, label %10
    i8 35, label %15
  ]

10:                                               ; preds = %23, %5, %5, %9, %9
  %11 = phi ptr [ %6, %9 ], [ %6, %9 ], [ %6, %5 ], [ %6, %5 ], [ %19, %23 ]
  %12 = getelementptr inbounds i8, ptr %11, i64 1
  br label %5

13:                                               ; preds = %8
  %14 = icmp eq i8 %7, 35
  br i1 %14, label %15, label %26

15:                                               ; preds = %9, %13
  %16 = phi i8 [ 35, %13 ], [ %7, %9 ]
  br label %17

17:                                               ; preds = %15, %20
  %18 = phi i8 [ %22, %20 ], [ %16, %15 ]
  %19 = phi ptr [ %21, %20 ], [ %6, %15 ]
  switch i8 %18, label %20 [
    i8 0, label %23
    i8 10, label %23
  ]

20:                                               ; preds = %17
  %21 = getelementptr inbounds i8, ptr %19, i64 1
  %22 = load i8, ptr %21, align 1
  br label %17

23:                                               ; preds = %17, %17
  %24 = icmp eq i8 %18, 10
  %25 = and i1 %4, %24
  br i1 %25, label %10, label %26

26:                                               ; preds = %13, %23, %9
  %27 = phi ptr [ %6, %9 ], [ %19, %23 ], [ %6, %13 ]
  store ptr %27, ptr %0, align 8
  ret void
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_toml_nav(ptr noundef %0, ptr nocapture noundef %1, i32 noundef %2) unnamed_addr {
  %4 = icmp eq i32 %2, 0
  br label %5

5:                                                ; preds = %59, %3
  %6 = phi ptr [ %0, %3 ], [ %60, %59 ]
  %7 = tail call fastcc ptr @up_serde_int_toml_parse_key_part(ptr noundef %1)
  %8 = load ptr, ptr %1, align 8
  br label %9

9:                                                ; preds = %12, %5
  %10 = phi ptr [ %8, %5 ], [ %13, %12 ]
  %11 = load i8, ptr %10, align 1
  switch i8 %11, label %20 [
    i8 32, label %12
    i8 9, label %12
    i8 35, label %14
  ]

12:                                               ; preds = %9, %9
  %13 = getelementptr inbounds i8, ptr %10, i64 1
  br label %9

14:                                               ; preds = %9, %17
  %15 = phi i8 [ %19, %17 ], [ %11, %9 ]
  %16 = phi ptr [ %18, %17 ], [ %10, %9 ]
  switch i8 %15, label %17 [
    i8 0, label %20
    i8 10, label %20
  ]

17:                                               ; preds = %14
  %18 = getelementptr inbounds i8, ptr %16, i64 1
  %19 = load i8, ptr %18, align 1
  br label %14

20:                                               ; preds = %9, %14, %14
  %21 = phi ptr [ %16, %14 ], [ %16, %14 ], [ %10, %9 ]
  store ptr %21, ptr %1, align 8
  %22 = load i8, ptr %21, align 1
  %23 = icmp eq i8 %22, 46
  br i1 %23, label %24, label %27

24:                                               ; preds = %20
  %25 = getelementptr inbounds i8, ptr %21, i64 1
  store ptr %25, ptr %1, align 8
  %26 = tail call ptr @up_json_obj_find(ptr noundef %6, ptr noundef %7)
  br label %40

27:                                               ; preds = %20
  %28 = tail call ptr @up_json_obj_find(ptr noundef %6, ptr noundef %7)
  br i1 %4, label %40, label %29

29:                                               ; preds = %27
  %30 = icmp eq ptr %28, null
  br i1 %30, label %34, label %31

31:                                               ; preds = %29
  %32 = load i8, ptr %28, align 8
  %33 = icmp eq i8 %32, 6
  br i1 %33, label %37, label %34

34:                                               ; preds = %31, %29
  %35 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  tail call void @up_json_obj_set_node(ptr noundef %6, ptr noundef %7, ptr noundef %35)
  %36 = tail call ptr @up_json_obj_find(ptr noundef %6, ptr noundef %7)
  br label %37

37:                                               ; preds = %31, %34
  %38 = phi ptr [ %36, %34 ], [ %28, %31 ]
  %39 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  tail call void @up_json_arr_append(ptr noundef %38, ptr noundef %39)
  tail call void @free(ptr noundef %7)
  br label %61

40:                                               ; preds = %24, %27
  %41 = phi ptr [ %26, %24 ], [ %28, %27 ]
  %42 = icmp eq ptr %41, null
  br i1 %42, label %43, label %46

43:                                               ; preds = %40
  %44 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  tail call void @up_json_obj_set_node(ptr noundef %6, ptr noundef %7, ptr noundef %44)
  %45 = tail call ptr @up_json_obj_find(ptr noundef %6, ptr noundef %7)
  br label %59

46:                                               ; preds = %40
  %47 = load i8, ptr %41, align 8
  %48 = icmp eq i8 %47, 6
  br i1 %48, label %49, label %59

49:                                               ; preds = %46
  %50 = getelementptr inbounds %serde_UpSerdeJNode, ptr %41, i64 0, i32 7
  %51 = load i64, ptr %50, align 8
  %52 = icmp sgt i64 %51, 0
  br i1 %52, label %53, label %59

53:                                               ; preds = %49
  %54 = getelementptr inbounds %serde_UpSerdeJNode, ptr %41, i64 0, i32 6
  %55 = load ptr, ptr %54, align 8
  %56 = getelementptr ptr, ptr %55, i64 %51
  %57 = getelementptr ptr, ptr %56, i64 -1
  %58 = load ptr, ptr %57, align 8
  br label %59

59:                                               ; preds = %46, %49, %53, %43
  %60 = phi ptr [ %58, %53 ], [ %41, %49 ], [ %41, %46 ], [ %45, %43 ]
  tail call void @free(ptr noundef %7)
  br i1 %23, label %5, label %61

61:                                               ; preds = %59, %37
  %62 = phi ptr [ %39, %37 ], [ %60, %59 ]
  ret ptr %62
}

; Function Attrs: nounwind optsize
define internal fastcc noalias noundef ptr @up_serde_int_toml_parse_key_part(ptr nocapture noundef %0) unnamed_addr {
  %2 = load ptr, ptr %0, align 8
  br label %3

3:                                                ; preds = %6, %1
  %4 = phi ptr [ %2, %1 ], [ %7, %6 ]
  %5 = load i8, ptr %4, align 1
  switch i8 %5, label %14 [
    i8 32, label %6
    i8 9, label %6
    i8 35, label %8
  ]

6:                                                ; preds = %3, %3
  %7 = getelementptr inbounds i8, ptr %4, i64 1
  br label %3

8:                                                ; preds = %3, %11
  %9 = phi i8 [ %13, %11 ], [ %5, %3 ]
  %10 = phi ptr [ %12, %11 ], [ %4, %3 ]
  switch i8 %9, label %11 [
    i8 0, label %14
    i8 10, label %14
  ]

11:                                               ; preds = %8
  %12 = getelementptr inbounds i8, ptr %10, i64 1
  %13 = load i8, ptr %12, align 1
  br label %8

14:                                               ; preds = %3, %8, %8
  %15 = phi ptr [ %10, %8 ], [ %10, %8 ], [ %4, %3 ]
  store ptr %15, ptr %0, align 8
  %16 = load i8, ptr %15, align 1
  switch i8 %16, label %19 [
    i8 34, label %17
    i8 39, label %17
    i8 0, label %33
  ]

17:                                               ; preds = %14, %14
  %18 = tail call fastcc ptr @up_serde_int_toml_parse_str(ptr noundef nonnull %0)
  br label %46

19:                                               ; preds = %14, %29
  %20 = phi ptr [ %30, %29 ], [ %15, %14 ]
  %21 = phi i8 [ %31, %29 ], [ %16, %14 ]
  %22 = and i8 %21, -33
  %23 = add i8 %22, -65
  %24 = icmp ult i8 %23, 26
  %25 = add i8 %21, -48
  %26 = icmp ult i8 %25, 10
  %27 = or i1 %26, %24
  br i1 %27, label %29, label %28

28:                                               ; preds = %19
  switch i8 %21, label %33 [
    i8 95, label %29
    i8 45, label %29
  ]

29:                                               ; preds = %28, %28, %19
  %30 = getelementptr inbounds i8, ptr %20, i64 1
  %31 = load i8, ptr %30, align 1
  %32 = icmp eq i8 %31, 0
  br i1 %32, label %33, label %19

33:                                               ; preds = %29, %28, %14
  %34 = phi ptr [ %15, %14 ], [ %20, %28 ], [ %30, %29 ]
  store ptr %34, ptr %0, align 8
  %35 = ptrtoint ptr %34 to i64
  %36 = ptrtoint ptr %15 to i64
  %37 = sub i64 %35, %36
  %38 = add i64 %37, 1
  %39 = tail call noalias ptr @malloc(i64 noundef %38)
  %40 = icmp eq ptr %39, null
  br i1 %40, label %46, label %41

41:                                               ; preds = %33
  %42 = icmp eq ptr %34, %15
  br i1 %42, label %44, label %43

43:                                               ; preds = %41
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %39, ptr nonnull align 1 %15, i64 %37, i1 false)
  br label %44

44:                                               ; preds = %43, %41
  %45 = getelementptr inbounds i8, ptr %39, i64 %37
  store i8 0, ptr %45, align 1
  br label %46

46:                                               ; preds = %44, %33, %17
  %47 = phi ptr [ %18, %17 ], [ null, %33 ], [ %39, %44 ]
  ret ptr %47
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_toml_parse_val(ptr nocapture noundef %0, i32 noundef %1) unnamed_addr {
  %3 = alloca ptr, align 8
  %4 = icmp sgt i32 %1, 128
  br i1 %4, label %5, label %7

5:                                                ; preds = %2
  %6 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %146

7:                                                ; preds = %2
  %8 = load ptr, ptr %0, align 8
  br label %9

9:                                                ; preds = %12, %7
  %10 = phi ptr [ %8, %7 ], [ %13, %12 ]
  %11 = load i8, ptr %10, align 1
  switch i8 %11, label %20 [
    i8 32, label %12
    i8 9, label %12
    i8 35, label %14
  ]

12:                                               ; preds = %9, %9
  %13 = getelementptr inbounds i8, ptr %10, i64 1
  br label %9

14:                                               ; preds = %9, %17
  %15 = phi i8 [ %19, %17 ], [ %11, %9 ]
  %16 = phi ptr [ %18, %17 ], [ %10, %9 ]
  switch i8 %15, label %17 [
    i8 0, label %20
    i8 10, label %20
  ]

17:                                               ; preds = %14
  %18 = getelementptr inbounds i8, ptr %16, i64 1
  %19 = load i8, ptr %18, align 1
  br label %14

20:                                               ; preds = %9, %14, %14
  %21 = phi ptr [ %16, %14 ], [ %16, %14 ], [ %10, %9 ]
  %22 = ptrtoint ptr %21 to i64
  store ptr %21, ptr %0, align 8
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3)
  store ptr %21, ptr %3, align 8
  %23 = load i8, ptr %21, align 1
  switch i8 %23, label %125 [
    i8 34, label %24
    i8 39, label %24
    i8 91, label %28
    i8 123, label %47
  ]

24:                                               ; preds = %20, %20
  %25 = call fastcc ptr @up_serde_int_toml_parse_str(ptr noundef nonnull %3)
  %26 = load ptr, ptr %3, align 8
  store ptr %26, ptr %0, align 8
  %27 = tail call fastcc ptr @up_serde_int_jstr(ptr noundef %25)
  tail call void @free(ptr noundef %25)
  br label %144

28:                                               ; preds = %20
  %29 = getelementptr inbounds i8, ptr %21, i64 1
  store ptr %29, ptr %3, align 8
  %30 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  %31 = add nsw i32 %1, 1
  br label %32

32:                                               ; preds = %43, %28
  call fastcc void @up_serde_int_toml_skip_ws(ptr noundef nonnull %3, i32 noundef 1)
  %33 = load ptr, ptr %3, align 8
  %34 = load i8, ptr %33, align 1
  switch i8 %34, label %37 [
    i8 93, label %35
    i8 0, label %45
  ]

35:                                               ; preds = %32
  %36 = getelementptr inbounds i8, ptr %33, i64 1
  br label %45

37:                                               ; preds = %32
  %38 = call fastcc ptr @up_serde_int_toml_parse_val(ptr noundef nonnull %3, i32 noundef %31)
  tail call void @up_json_arr_append(ptr noundef %30, ptr noundef %38)
  call fastcc void @up_serde_int_toml_skip_ws(ptr noundef nonnull %3, i32 noundef 1)
  %39 = load ptr, ptr %3, align 8
  %40 = load i8, ptr %39, align 1
  switch i8 %40, label %45 [
    i8 44, label %43
    i8 93, label %41
  ]

41:                                               ; preds = %37
  %42 = getelementptr inbounds i8, ptr %39, i64 1
  br label %45

43:                                               ; preds = %37
  %44 = getelementptr inbounds i8, ptr %39, i64 1
  store ptr %44, ptr %3, align 8
  br label %32

45:                                               ; preds = %32, %37, %41, %35
  %46 = phi ptr [ %42, %41 ], [ %36, %35 ], [ %33, %32 ], [ %39, %37 ]
  store ptr %46, ptr %0, align 8
  br label %144

47:                                               ; preds = %20
  %48 = getelementptr inbounds i8, ptr %21, i64 1
  store ptr %48, ptr %3, align 8
  %49 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %50 = add nsw i32 %1, 1
  br label %51

51:                                               ; preds = %56, %47
  %52 = phi ptr [ %48, %47 ], [ %57, %56 ]
  %53 = load i8, ptr %52, align 1
  switch i8 %53, label %64 [
    i8 32, label %54
    i8 9, label %54
    i8 35, label %58
  ]

54:                                               ; preds = %51, %51
  %55 = getelementptr inbounds i8, ptr %52, i64 1
  br label %56

56:                                               ; preds = %54, %121
  %57 = phi ptr [ %55, %54 ], [ %122, %121 ]
  br label %51

58:                                               ; preds = %51, %61
  %59 = phi i8 [ %63, %61 ], [ %53, %51 ]
  %60 = phi ptr [ %62, %61 ], [ %52, %51 ]
  switch i8 %59, label %61 [
    i8 0, label %64
    i8 10, label %64
  ]

61:                                               ; preds = %58
  %62 = getelementptr inbounds i8, ptr %60, i64 1
  %63 = load i8, ptr %62, align 1
  br label %58

64:                                               ; preds = %58, %58, %51
  %65 = phi ptr [ %52, %51 ], [ %60, %58 ], [ %60, %58 ]
  store ptr %65, ptr %3, align 8
  %66 = load i8, ptr %65, align 1
  switch i8 %66, label %69 [
    i8 125, label %67
    i8 0, label %123
  ]

67:                                               ; preds = %64
  %68 = getelementptr inbounds i8, ptr %65, i64 1
  br label %123

69:                                               ; preds = %64, %97
  %70 = phi ptr [ %98, %97 ], [ %49, %64 ]
  %71 = call fastcc ptr @up_serde_int_toml_parse_key_part(ptr noundef nonnull %3)
  %72 = load ptr, ptr %3, align 8
  br label %73

73:                                               ; preds = %76, %69
  %74 = phi ptr [ %72, %69 ], [ %77, %76 ]
  %75 = load i8, ptr %74, align 1
  switch i8 %75, label %84 [
    i8 32, label %76
    i8 9, label %76
    i8 35, label %78
  ]

76:                                               ; preds = %73, %73
  %77 = getelementptr inbounds i8, ptr %74, i64 1
  br label %73

78:                                               ; preds = %73, %81
  %79 = phi i8 [ %83, %81 ], [ %75, %73 ]
  %80 = phi ptr [ %82, %81 ], [ %74, %73 ]
  switch i8 %79, label %81 [
    i8 0, label %84
    i8 10, label %84
  ]

81:                                               ; preds = %78
  %82 = getelementptr inbounds i8, ptr %80, i64 1
  %83 = load i8, ptr %82, align 1
  br label %78

84:                                               ; preds = %73, %78, %78
  %85 = phi ptr [ %80, %78 ], [ %80, %78 ], [ %74, %73 ]
  store ptr %85, ptr %3, align 8
  %86 = load i8, ptr %85, align 1
  switch i8 %86, label %103 [
    i8 46, label %87
    i8 61, label %99
  ]

87:                                               ; preds = %84
  %88 = getelementptr inbounds i8, ptr %85, i64 1
  store ptr %88, ptr %3, align 8
  %89 = tail call ptr @up_json_obj_find(ptr noundef %70, ptr noundef %71)
  %90 = icmp eq ptr %89, null
  br i1 %90, label %94, label %91

91:                                               ; preds = %87
  %92 = load i8, ptr %89, align 8
  %93 = icmp eq i8 %92, 7
  br i1 %93, label %97, label %94

94:                                               ; preds = %91, %87
  %95 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  tail call void @up_json_obj_set_node(ptr noundef %70, ptr noundef %71, ptr noundef %95)
  %96 = tail call ptr @up_json_obj_find(ptr noundef %70, ptr noundef %71)
  br label %97

97:                                               ; preds = %94, %91
  %98 = phi ptr [ %96, %94 ], [ %89, %91 ]
  tail call void @free(ptr noundef %71)
  br label %69

99:                                               ; preds = %84
  %100 = getelementptr inbounds i8, ptr %85, i64 1
  store ptr %100, ptr %3, align 8
  %101 = call fastcc ptr @up_serde_int_toml_parse_val(ptr noundef nonnull %3, i32 noundef %50)
  tail call void @up_json_obj_set_node(ptr noundef %70, ptr noundef %71, ptr noundef %101)
  %102 = load ptr, ptr %3, align 8
  br label %103

103:                                              ; preds = %84, %99
  %104 = phi ptr [ %102, %99 ], [ %85, %84 ]
  tail call void @free(ptr noundef %71)
  br label %105

105:                                              ; preds = %108, %103
  %106 = phi ptr [ %104, %103 ], [ %109, %108 ]
  %107 = load i8, ptr %106, align 1
  switch i8 %107, label %116 [
    i8 32, label %108
    i8 9, label %108
    i8 35, label %110
  ]

108:                                              ; preds = %105, %105
  %109 = getelementptr inbounds i8, ptr %106, i64 1
  br label %105

110:                                              ; preds = %105, %113
  %111 = phi i8 [ %115, %113 ], [ %107, %105 ]
  %112 = phi ptr [ %114, %113 ], [ %106, %105 ]
  switch i8 %111, label %113 [
    i8 0, label %116
    i8 10, label %116
  ]

113:                                              ; preds = %110
  %114 = getelementptr inbounds i8, ptr %112, i64 1
  %115 = load i8, ptr %114, align 1
  br label %110

116:                                              ; preds = %105, %110, %110
  %117 = phi ptr [ %112, %110 ], [ %112, %110 ], [ %106, %105 ]
  store ptr %117, ptr %3, align 8
  %118 = load i8, ptr %117, align 1
  switch i8 %118, label %123 [
    i8 44, label %121
    i8 125, label %119
  ]

119:                                              ; preds = %116
  %120 = getelementptr inbounds i8, ptr %117, i64 1
  br label %123

121:                                              ; preds = %116
  %122 = getelementptr inbounds i8, ptr %117, i64 1
  store ptr %122, ptr %3, align 8
  br label %56

123:                                              ; preds = %64, %116, %119, %67
  %124 = phi ptr [ %120, %119 ], [ %68, %67 ], [ %65, %64 ], [ %117, %116 ]
  store ptr %124, ptr %0, align 8
  br label %144

125:                                              ; preds = %20, %128
  %126 = phi i8 [ %130, %128 ], [ %23, %20 ]
  %127 = phi ptr [ %129, %128 ], [ %21, %20 ]
  switch i8 %126, label %128 [
    i8 0, label %131
    i8 10, label %131
    i8 13, label %131
    i8 35, label %131
    i8 44, label %131
    i8 93, label %131
    i8 125, label %131
  ]

128:                                              ; preds = %125
  %129 = getelementptr inbounds i8, ptr %127, i64 1
  %130 = load i8, ptr %129, align 1
  br label %125

131:                                              ; preds = %125, %125, %125, %125, %125, %125, %125
  store ptr %127, ptr %3, align 8
  %132 = icmp ugt ptr %127, %21
  br i1 %132, label %133, label %139

133:                                              ; preds = %131, %137
  %134 = phi ptr [ %135, %137 ], [ %127, %131 ]
  %135 = getelementptr inbounds i8, ptr %134, i64 -1
  %136 = load i8, ptr %135, align 1
  switch i8 %136, label %139 [
    i8 32, label %137
    i8 9, label %137
  ]

137:                                              ; preds = %133, %133
  %138 = icmp ugt ptr %135, %21
  br i1 %138, label %133, label %139

139:                                              ; preds = %137, %133, %131
  %140 = phi ptr [ %127, %131 ], [ %134, %133 ], [ %21, %137 ]
  store ptr %127, ptr %0, align 8
  %141 = ptrtoint ptr %140 to i64
  %142 = sub i64 %141, %22
  %143 = tail call fastcc ptr @up_serde_int_infer_scalar(ptr noundef nonnull %21, i64 noundef %142)
  br label %144

144:                                              ; preds = %139, %123, %45, %24
  %145 = phi ptr [ %27, %24 ], [ %30, %45 ], [ %49, %123 ], [ %143, %139 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3)
  br label %146

146:                                              ; preds = %144, %5
  %147 = phi ptr [ %6, %5 ], [ %145, %144 ]
  ret ptr %147
}

; Function Attrs: nounwind optsize
define internal ptr @up_serde_toml_stringify(i64 noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = tail call ptr @up_json_node_of(i64 noundef %0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  call fastcc void @up_serde_int_toml_write_table(ptr noundef nonnull %2, ptr noundef %3, ptr noundef nonnull @.serde_str)
  %4 = load ptr, ptr %2, align 8
  %5 = icmp eq ptr %4, null
  %6 = select i1 %5, ptr @.serde_str, ptr %4
  %7 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %8 = load i64, ptr %7, align 8
  %9 = call ptr @up_str_copy_scope(ptr noundef nonnull %6, i64 noundef %8)
  %10 = load ptr, ptr %2, align 8
  call void @free(ptr noundef %10)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %9
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_toml_write_table(ptr noundef %0, ptr noundef readonly %1, ptr noundef readonly %2) unnamed_addr {
  %4 = alloca %serde_UpSerdeSB, align 8
  %_sd_d0 = load i32, ptr @up_g_serde_enc_depth, align 4
  %_sd_ov = icmp sge i32 %_sd_d0, 128
  br i1 %_sd_ov, label %_sd_bail, label %_sd_go

_sd_bail:
  ret void

_sd_go:
  %_sd_d1 = add nsw i32 %_sd_d0, 1
  store i32 %_sd_d1, ptr @up_g_serde_enc_depth, align 4
  %5 = icmp eq ptr %1, null
  br i1 %5, label %104, label %6

6:                                                ; preds = %3
  %7 = load i8, ptr %1, align 8
  %8 = icmp eq i8 %7, 7
  br i1 %8, label %9, label %104

9:                                                ; preds = %6
  %10 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 7
  %11 = load i64, ptr %10, align 8
  %12 = icmp sgt i64 %11, 0
  br i1 %12, label %13, label %104

13:                                               ; preds = %9
  %14 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 6
  %15 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 5
  br label %23

16:                                               ; preds = %50
  %17 = icmp sgt i64 %51, 0
  br i1 %17, label %18, label %104

18:                                               ; preds = %16
  %19 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 6
  %20 = icmp eq ptr %2, null
  %21 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 5
  %22 = getelementptr inbounds %serde_UpSerdeSB, ptr %0, i64 0, i32 1
  br label %54

23:                                               ; preds = %13, %50
  %24 = phi i64 [ %11, %13 ], [ %51, %50 ]
  %25 = phi i64 [ 0, %13 ], [ %52, %50 ]
  %26 = load ptr, ptr %14, align 8
  %27 = getelementptr inbounds ptr, ptr %26, i64 %25
  %28 = load ptr, ptr %27, align 8
  %29 = load i8, ptr %28, align 8
  %30 = icmp eq i8 %29, 6
  br i1 %30, label %31, label %41

31:                                               ; preds = %23
  %32 = getelementptr inbounds %serde_UpSerdeJNode, ptr %28, i64 0, i32 7
  %33 = load i64, ptr %32, align 8
  %34 = icmp sgt i64 %33, 0
  br i1 %34, label %35, label %41

35:                                               ; preds = %31
  %36 = getelementptr inbounds %serde_UpSerdeJNode, ptr %28, i64 0, i32 6
  %37 = load ptr, ptr %36, align 8
  %38 = load ptr, ptr %37, align 8
  %39 = load i8, ptr %38, align 8
  %40 = icmp eq i8 %39, 7
  br label %41

41:                                               ; preds = %35, %31, %23
  %42 = phi i1 [ false, %31 ], [ false, %23 ], [ %40, %35 ]
  %43 = icmp eq i8 %29, 7
  %44 = select i1 %43, i1 true, i1 %42
  br i1 %44, label %50, label %45

45:                                               ; preds = %41
  %46 = load ptr, ptr %15, align 8
  %47 = getelementptr inbounds ptr, ptr %46, i64 %25
  %48 = load ptr, ptr %47, align 8
  tail call fastcc void @up_serde_int_toml_write_key(ptr noundef %0, ptr noundef %48)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.22, i64 noundef 3)
  tail call fastcc void @up_serde_int_toml_write_inline(ptr noundef %0, ptr noundef nonnull %28)
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 10)
  %49 = load i64, ptr %10, align 8
  br label %50

50:                                               ; preds = %45, %41
  %51 = phi i64 [ %49, %45 ], [ %24, %41 ]
  %52 = add nuw nsw i64 %25, 1
  %53 = icmp slt i64 %52, %51
  br i1 %53, label %23, label %16

54:                                               ; preds = %18, %99
  %55 = phi i64 [ 0, %18 ], [ %101, %99 ]
  %56 = load ptr, ptr %19, align 8
  %57 = getelementptr inbounds ptr, ptr %56, i64 %55
  %58 = load ptr, ptr %57, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %4)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %4, i8 0, i64 24, i1 false)
  br i1 %20, label %64, label %59

59:                                               ; preds = %54
  %60 = load i8, ptr %2, align 1
  %61 = icmp eq i8 %60, 0
  br i1 %61, label %64, label %62

62:                                               ; preds = %59
  %63 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %2)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %4, ptr noundef nonnull %2, i64 noundef %63)
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext 46)
  br label %64

64:                                               ; preds = %62, %59, %54
  %65 = load ptr, ptr %21, align 8
  %66 = getelementptr inbounds ptr, ptr %65, i64 %55
  %67 = load ptr, ptr %66, align 8
  call fastcc void @up_serde_int_toml_write_key(ptr noundef nonnull %4, ptr noundef %67)
  %68 = load i8, ptr %58, align 8
  switch i8 %68, label %99 [
    i8 7, label %69
    i8 6, label %75
  ]

69:                                               ; preds = %64
  %70 = load i64, ptr %22, align 8
  %71 = icmp eq i64 %70, 0
  br i1 %71, label %73, label %72

72:                                               ; preds = %69
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %0, i8 noundef signext 10)
  br label %73

73:                                               ; preds = %72, %69
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %0, i8 noundef signext 91)
  %74 = load ptr, ptr %4, align 8
  tail call fastcc void @up_serde_int_sb_str(ptr noundef nonnull %0, ptr noundef %74)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %0, ptr noundef nonnull @.serde_str.23, i64 noundef 2)
  tail call fastcc void @up_serde_int_toml_write_table(ptr noundef nonnull %0, ptr noundef nonnull %58, ptr noundef %74)
  br label %99

75:                                               ; preds = %64
  %76 = getelementptr inbounds %serde_UpSerdeJNode, ptr %58, i64 0, i32 7
  %77 = load i64, ptr %76, align 8
  %78 = icmp sgt i64 %77, 0
  br i1 %78, label %79, label %99

79:                                               ; preds = %75
  %80 = getelementptr inbounds %serde_UpSerdeJNode, ptr %58, i64 0, i32 6
  %81 = load ptr, ptr %80, align 8
  %82 = load ptr, ptr %81, align 8
  %83 = load i8, ptr %82, align 8
  %84 = icmp eq i8 %83, 7
  br i1 %84, label %85, label %99

85:                                               ; preds = %79
  %86 = load ptr, ptr %4, align 8
  br label %87

87:                                               ; preds = %85, %92
  %88 = phi i64 [ 0, %85 ], [ %96, %92 ]
  %89 = load i64, ptr %22, align 8
  %90 = icmp eq i64 %89, 0
  br i1 %90, label %92, label %91

91:                                               ; preds = %87
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %0, i8 noundef signext 10)
  br label %92

92:                                               ; preds = %91, %87
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %0, ptr noundef nonnull @.serde_str.54, i64 noundef 2)
  tail call fastcc void @up_serde_int_sb_str(ptr noundef nonnull %0, ptr noundef %86)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %0, ptr noundef nonnull @.serde_str.55, i64 noundef 3)
  %93 = load ptr, ptr %80, align 8
  %94 = getelementptr inbounds ptr, ptr %93, i64 %88
  %95 = load ptr, ptr %94, align 8
  tail call fastcc void @up_serde_int_toml_write_table(ptr noundef nonnull %0, ptr noundef %95, ptr noundef %86)
  %96 = add nuw nsw i64 %88, 1
  %97 = load i64, ptr %76, align 8
  %98 = icmp slt i64 %96, %97
  br i1 %98, label %87, label %99

99:                                               ; preds = %92, %64, %75, %79, %73
  %100 = load ptr, ptr %4, align 8
  tail call void @free(ptr noundef %100)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %4)
  %101 = add nuw nsw i64 %55, 1
  %102 = load i64, ptr %10, align 8
  %103 = icmp slt i64 %101, %102
  br i1 %103, label %54, label %104

104:                                              ; preds = %99, %9, %16, %3, %6
  store i32 %_sd_d0, ptr @up_g_serde_enc_depth, align 4
  ret void
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_yaml_parse(ptr noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeYCtx, align 8
  %3 = icmp eq ptr %0, null
  br i1 %3, label %7, label %4

4:                                                ; preds = %1
  %5 = load i8, ptr %0, align 1
  %6 = icmp eq i8 %5, 0
  br i1 %6, label %7, label %10

7:                                                ; preds = %4, %1
  %8 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  %9 = tail call i64 @up_json_wrap(ptr noundef %8, i8 noundef signext 1)
  br label %117

10:                                               ; preds = %4
  %11 = tail call noalias dereferenceable_or_null(1536) ptr @malloc(i64 noundef 1536)
  %12 = icmp eq ptr %11, null
  br i1 %12, label %13, label %16

13:                                               ; preds = %10
  %14 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  %15 = tail call i64 @up_json_wrap(ptr noundef %14, i8 noundef signext 1)
  br label %117

16:                                               ; preds = %10, %103
  %17 = phi i8 [ %107, %103 ], [ %5, %10 ]
  %18 = phi i64 [ %106, %103 ], [ 64, %10 ]
  %19 = phi ptr [ %32, %103 ], [ %0, %10 ]
  %20 = phi ptr [ %105, %103 ], [ %11, %10 ]
  %21 = phi i64 [ %104, %103 ], [ 0, %10 ]
  %22 = ptrtoint ptr %19 to i64
  br label %23

23:                                               ; preds = %16, %26
  %24 = phi i8 [ %28, %26 ], [ %17, %16 ]
  %25 = phi ptr [ %27, %26 ], [ %19, %16 ]
  switch i8 %24, label %26 [
    i8 0, label %29
    i8 10, label %29
  ]

26:                                               ; preds = %23
  %27 = getelementptr inbounds i8, ptr %25, i64 1
  %28 = load i8, ptr %27, align 1
  br label %23

29:                                               ; preds = %23, %23
  %30 = icmp eq i8 %24, 10
  %31 = zext i1 %30 to i64
  %32 = getelementptr inbounds i8, ptr %25, i64 %31
  %33 = icmp ugt ptr %25, %19
  br i1 %33, label %34, label %39

34:                                               ; preds = %29
  %35 = getelementptr inbounds i8, ptr %25, i64 -1
  %36 = load i8, ptr %35, align 1
  %37 = icmp eq i8 %36, 13
  %38 = select i1 %37, ptr %35, ptr %25
  br label %39

39:                                               ; preds = %34, %29
  %40 = phi ptr [ %25, %29 ], [ %38, %34 ]
  %41 = ptrtoint ptr %40 to i64
  %42 = icmp ult ptr %19, %40
  br i1 %42, label %43, label %60

43:                                               ; preds = %39
  %44 = sub i64 %41, %22
  %45 = getelementptr i8, ptr %19, i64 %44
  br label %46

46:                                               ; preds = %43, %50
  %47 = phi ptr [ %54, %50 ], [ %19, %43 ]
  %48 = phi i32 [ %53, %50 ], [ 0, %43 ]
  %49 = load i8, ptr %47, align 1
  switch i8 %49, label %56 [
    i8 32, label %50
    i8 9, label %50
  ]

50:                                               ; preds = %46, %46
  %51 = icmp eq i8 %49, 9
  %52 = select i1 %51, i32 2, i32 1
  %53 = add nuw nsw i32 %52, %48
  %54 = getelementptr inbounds i8, ptr %47, i64 1
  %55 = icmp eq ptr %54, %45
  br i1 %55, label %56, label %46

56:                                               ; preds = %46, %50
  %57 = phi i32 [ %53, %50 ], [ %48, %46 ]
  %58 = phi ptr [ %45, %50 ], [ %47, %46 ]
  %59 = ptrtoint ptr %58 to i64
  br label %60

60:                                               ; preds = %56, %39
  %61 = phi i64 [ %59, %56 ], [ %22, %39 ]
  %62 = phi i32 [ %57, %56 ], [ 0, %39 ]
  %63 = phi ptr [ %58, %56 ], [ %19, %39 ]
  %64 = icmp ugt ptr %40, %63
  br i1 %64, label %65, label %74

65:                                               ; preds = %60
  %66 = sub i64 %61, %41
  %67 = getelementptr i8, ptr %40, i64 %66
  br label %68

68:                                               ; preds = %65, %72
  %69 = phi ptr [ %70, %72 ], [ %40, %65 ]
  %70 = getelementptr inbounds i8, ptr %69, i64 -1
  %71 = load i8, ptr %70, align 1
  switch i8 %71, label %74 [
    i8 32, label %72
    i8 9, label %72
  ]

72:                                               ; preds = %68, %68
  %73 = icmp ugt ptr %70, %63
  br i1 %73, label %68, label %74

74:                                               ; preds = %72, %68, %60
  %75 = phi ptr [ %40, %60 ], [ %69, %68 ], [ %67, %72 ]
  %76 = icmp eq ptr %63, %75
  br i1 %76, label %103, label %77

77:                                               ; preds = %74
  %78 = load i8, ptr %63, align 1
  %79 = icmp eq i8 %78, 35
  br i1 %79, label %103, label %80

80:                                               ; preds = %77
  %81 = ptrtoint ptr %75 to i64
  %82 = sub i64 %81, %61
  %83 = icmp eq i64 %82, 3
  br i1 %83, label %84, label %90

84:                                               ; preds = %80
  %85 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(3) %63, ptr noundef nonnull dereferenceable(3) @.serde_str.25, i64 noundef 3)
  %86 = icmp eq i32 %85, 0
  br i1 %86, label %103, label %87

87:                                               ; preds = %84
  %88 = tail call i32 @memcmp(ptr noundef nonnull dereferenceable(3) %63, ptr noundef nonnull dereferenceable(3) @.serde_str.26, i64 noundef 3)
  %89 = icmp eq i32 %88, 0
  br i1 %89, label %103, label %90

90:                                               ; preds = %87, %80
  %91 = icmp eq i64 %21, %18
  br i1 %91, label %92, label %96

92:                                               ; preds = %90
  %93 = shl i64 %18, 1
  %94 = mul i64 %18, 48
  %95 = tail call ptr @realloc(ptr noundef %20, i64 noundef %94)
  br label %96

96:                                               ; preds = %92, %90
  %97 = phi ptr [ %95, %92 ], [ %20, %90 ]
  %98 = phi i64 [ %93, %92 ], [ %18, %90 ]
  %99 = getelementptr inbounds %serde_UpSerdeYLine, ptr %97, i64 %21
  store ptr %63, ptr %99, align 8
  %100 = getelementptr inbounds %serde_UpSerdeYLine, ptr %97, i64 %21, i32 1
  store i64 %82, ptr %100, align 8
  %101 = getelementptr inbounds %serde_UpSerdeYLine, ptr %97, i64 %21, i32 2
  store i32 %62, ptr %101, align 8
  %102 = add i64 %21, 1
  br label %103

103:                                              ; preds = %84, %87, %74, %77, %96
  %104 = phi i64 [ %102, %96 ], [ %21, %77 ], [ %21, %74 ], [ %21, %87 ], [ %21, %84 ]
  %105 = phi ptr [ %97, %96 ], [ %20, %77 ], [ %20, %74 ], [ %20, %87 ], [ %20, %84 ]
  %106 = phi i64 [ %98, %96 ], [ %18, %77 ], [ %18, %74 ], [ %18, %87 ], [ %18, %84 ]
  %107 = load i8, ptr %32, align 1
  %108 = icmp eq i8 %107, 0
  br i1 %108, label %109, label %16

109:                                              ; preds = %103
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %2)
  store ptr %105, ptr %2, align 8
  %110 = getelementptr inbounds %serde_UpSerdeYCtx, ptr %2, i64 0, i32 1
  store i64 %104, ptr %110, align 8
  %111 = getelementptr inbounds %serde_UpSerdeYCtx, ptr %2, i64 0, i32 2
  store i64 0, ptr %111, align 8
  %112 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %113 = getelementptr inbounds %serde_UpSerdeYCtx, ptr %2, i64 0, i32 3
  store ptr %112, ptr %113, align 8
  %114 = call fastcc ptr @up_serde_int_yaml_parse_block(ptr noundef nonnull %2, i32 noundef 0, i32 noundef 0)
  %115 = load ptr, ptr %113, align 8
  call void @up_json_free_node(ptr noundef %115)
  call void @free(ptr noundef %105)
  %116 = call i64 @up_json_wrap(ptr noundef %114, i8 noundef signext 1)
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %2)
  br label %117

117:                                              ; preds = %13, %109, %7
  %118 = phi i64 [ %9, %7 ], [ %116, %109 ], [ %15, %13 ]
  ret i64 %118
}

; Function Attrs: mustprogress nofree nounwind optsize willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)

; Function Attrs: mustprogress nofree nounwind optsize willreturn memory(argmem: read)

; Function Attrs: mustprogress nounwind optsize willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_yaml_parse_block(ptr noundef %0, i32 noundef %1, i32 noundef %2) unnamed_addr {
  %4 = icmp sgt i32 %2, 128
  br i1 %4, label %11, label %5

5:                                                ; preds = %3
  %6 = getelementptr inbounds %serde_UpSerdeYCtx, ptr %0, i64 0, i32 2
  %7 = load i64, ptr %6, align 8
  %8 = getelementptr inbounds %serde_UpSerdeYCtx, ptr %0, i64 0, i32 1
  %9 = load i64, ptr %8, align 8
  %10 = icmp ult i64 %7, %9
  br i1 %10, label %13, label %11

11:                                               ; preds = %5, %3
  %12 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %379

13:                                               ; preds = %5
  %14 = load ptr, ptr %0, align 8
  %15 = getelementptr inbounds %serde_UpSerdeYLine, ptr %14, i64 %7, i32 2
  %16 = load i32, ptr %15, align 8
  %17 = icmp slt i32 %16, %1
  br i1 %17, label %18, label %20

18:                                               ; preds = %13
  %19 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %379

20:                                               ; preds = %13
  %21 = getelementptr inbounds %serde_UpSerdeYLine, ptr %14, i64 %7
  %22 = load ptr, ptr %21, align 8
  %23 = getelementptr inbounds i8, ptr %21, i64 8
  %24 = load i64, ptr %23, align 8
  %25 = icmp eq i64 %24, 0
  br i1 %25, label %209, label %26

26:                                               ; preds = %20
  %27 = load i8, ptr %22, align 1
  %28 = icmp eq i8 %27, 45
  br i1 %28, label %29, label %209

29:                                               ; preds = %26
  %30 = icmp eq i64 %24, 1
  br i1 %30, label %34, label %31

31:                                               ; preds = %29
  %32 = getelementptr inbounds i8, ptr %22, i64 1
  %33 = load i8, ptr %32, align 1
  switch i8 %33, label %209 [
    i8 32, label %34
    i8 9, label %34
  ]

34:                                               ; preds = %29, %31, %31
  %35 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  %36 = load i64, ptr %6, align 8
  %37 = load i64, ptr %8, align 8
  %38 = icmp ult i64 %36, %37
  br i1 %38, label %39, label %379

39:                                               ; preds = %34
  %40 = add i32 %16, 1
  %41 = add nsw i32 %2, 1
  br label %42

42:                                               ; preds = %39, %204
  %43 = phi i64 [ %36, %39 ], [ %206, %204 ]
  %44 = load ptr, ptr %0, align 8
  %45 = getelementptr inbounds %serde_UpSerdeYLine, ptr %44, i64 %43
  %46 = load ptr, ptr %45, align 8
  %47 = getelementptr inbounds i8, ptr %45, i64 8
  %48 = load i64, ptr %47, align 8
  %49 = getelementptr inbounds i8, ptr %45, i64 16
  %50 = load i32, ptr %49, align 8
  %51 = icmp ne i32 %50, %16
  %52 = icmp eq i64 %48, 0
  %53 = select i1 %51, i1 true, i1 %52
  br i1 %53, label %379, label %54

54:                                               ; preds = %42
  %55 = load i8, ptr %46, align 1
  %56 = icmp eq i8 %55, 45
  br i1 %56, label %57, label %379

57:                                               ; preds = %54
  %58 = icmp eq i64 %48, 1
  br i1 %58, label %74, label %59

59:                                               ; preds = %57
  %60 = getelementptr inbounds i8, ptr %46, i64 1
  %61 = load i8, ptr %60, align 1
  switch i8 %61, label %379 [
    i8 32, label %62
    i8 9, label %62
  ]

62:                                               ; preds = %59, %59
  %63 = add i64 %48, -1
  br label %64

64:                                               ; preds = %62, %70
  %65 = phi i64 [ %72, %70 ], [ %63, %62 ]
  %66 = phi ptr [ %68, %70 ], [ %46, %62 ]
  %67 = phi i32 [ %71, %70 ], [ 1, %62 ]
  %68 = getelementptr inbounds i8, ptr %66, i64 1
  %69 = load i8, ptr %68, align 1
  switch i8 %69, label %77 [
    i8 32, label %70
    i8 9, label %70
  ]

70:                                               ; preds = %64, %64
  %71 = add nuw nsw i32 %67, 1
  %72 = add i64 %65, -1
  %73 = icmp eq i64 %72, 0
  br i1 %73, label %74, label %64

74:                                               ; preds = %70, %57
  %75 = add i64 %43, 1
  store i64 %75, ptr %6, align 8
  %76 = tail call fastcc ptr @up_serde_int_yaml_parse_block(ptr noundef nonnull %0, i32 noundef %40, i32 noundef %41)
  br label %204

77:                                               ; preds = %64
  %78 = add i64 %43, 1
  store i64 %78, ptr %6, align 8
  %79 = tail call fastcc i32 @up_serde_int_yaml_find_colon(ptr noundef nonnull %68, i64 noundef %65)
  %80 = icmp sgt i32 %79, -1
  br i1 %80, label %81, label %202

81:                                               ; preds = %77
  %82 = load i8, ptr %68, align 1
  switch i8 %82, label %83 [
    i8 123, label %202
    i8 91, label %202
    i8 34, label %202
    i8 39, label %202
  ]

83:                                               ; preds = %81
  %84 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %85 = zext nneg i32 %79 to i64
  %86 = add nuw nsw i64 %85, 1
  %87 = getelementptr inbounds i8, ptr %66, i64 %86
  %88 = icmp eq i32 %79, 0
  br i1 %88, label %96, label %89

89:                                               ; preds = %83, %94
  %90 = phi i64 [ %91, %94 ], [ %86, %83 ]
  %91 = add nsw i64 %90, -1
  %92 = getelementptr inbounds i8, ptr %66, i64 %91
  %93 = load i8, ptr %92, align 1
  switch i8 %93, label %96 [
    i8 32, label %94
    i8 9, label %94
  ]

94:                                               ; preds = %89, %89
  %95 = icmp ugt i64 %90, 2
  br i1 %95, label %89, label %96

96:                                               ; preds = %94, %89, %83
  %97 = phi i64 [ %86, %83 ], [ %90, %89 ], [ 1, %94 ]
  %98 = add nsw i64 %97, -1
  %99 = tail call noalias ptr @malloc(i64 noundef %97)
  %100 = icmp eq ptr %99, null
  br i1 %100, label %106, label %101

101:                                              ; preds = %96
  %102 = icmp eq i64 %98, 0
  br i1 %102, label %104, label %103

103:                                              ; preds = %101
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %99, ptr nonnull align 1 %68, i64 %98, i1 false)
  br label %104

104:                                              ; preds = %103, %101
  %105 = getelementptr inbounds i8, ptr %99, i64 %98
  store i8 0, ptr %105, align 1
  br label %106

106:                                              ; preds = %96, %104
  %107 = xor i64 %85, -1
  %108 = add i64 %65, %107
  %109 = icmp eq i64 %108, 0
  br i1 %109, label %119, label %110

110:                                              ; preds = %106, %115
  %111 = phi ptr [ %113, %115 ], [ %87, %106 ]
  %112 = phi i64 [ %116, %115 ], [ %108, %106 ]
  %113 = getelementptr inbounds i8, ptr %111, i64 1
  %114 = load i8, ptr %113, align 1
  switch i8 %114, label %118 [
    i8 32, label %115
    i8 9, label %115
  ]

115:                                              ; preds = %110, %110
  %116 = add i64 %112, -1
  %117 = icmp eq i64 %116, 0
  br i1 %117, label %119, label %110

118:                                              ; preds = %110
  switch i64 %112, label %132 [
    i64 2, label %123
    i64 1, label %122
  ]

119:                                              ; preds = %115, %106
  %120 = add i32 %40, %67
  %121 = tail call fastcc ptr @up_serde_int_yaml_parse_block(ptr noundef nonnull %0, i32 noundef %120, i32 noundef %41)
  br label %134

122:                                              ; preds = %118
  switch i8 %114, label %132 [
    i8 124, label %127
    i8 62, label %127
  ]

123:                                              ; preds = %118
  switch i8 %114, label %132 [
    i8 124, label %124
    i8 62, label %124
  ]

124:                                              ; preds = %123, %123
  %125 = getelementptr inbounds i8, ptr %111, i64 2
  %126 = load i8, ptr %125, align 1
  switch i8 %126, label %132 [
    i8 45, label %127
    i8 43, label %127
  ]

127:                                              ; preds = %124, %124, %122, %122
  %128 = add nsw i32 %67, %16
  %129 = icmp eq i8 %114, 62
  %130 = zext i1 %129 to i32
  %131 = tail call fastcc ptr @up_serde_int_yaml_read_block_scalar(ptr noundef nonnull %0, i32 noundef %128, i32 noundef %130)
  br label %134

132:                                              ; preds = %122, %124, %123, %118
  %133 = tail call fastcc ptr @up_serde_int_yaml_parse_scalar(ptr noundef nonnull %0, ptr noundef nonnull %113, i64 noundef %112)
  br label %134

134:                                              ; preds = %127, %132, %119
  %135 = phi ptr [ %131, %127 ], [ %133, %132 ], [ %121, %119 ]
  tail call void @up_json_obj_set_node(ptr noundef %84, ptr noundef %99, ptr noundef %135)
  tail call void @free(ptr noundef %99)
  %136 = add nsw i32 %67, %16
  %137 = load i64, ptr %6, align 8
  %138 = load i64, ptr %8, align 8
  %139 = icmp ult i64 %137, %138
  br i1 %139, label %140, label %204

140:                                              ; preds = %134
  %141 = add nsw i32 %136, 1
  br label %142

142:                                              ; preds = %140, %197
  %143 = phi i64 [ %137, %140 ], [ %199, %197 ]
  %144 = load ptr, ptr %0, align 8
  %145 = getelementptr inbounds %serde_UpSerdeYLine, ptr %144, i64 %143, i32 2
  %146 = load i32, ptr %145, align 8
  %147 = icmp slt i32 %146, %136
  br i1 %147, label %204, label %148

148:                                              ; preds = %142
  %149 = getelementptr inbounds %serde_UpSerdeYLine, ptr %144, i64 %143
  %150 = load ptr, ptr %149, align 8
  %151 = getelementptr inbounds i8, ptr %149, i64 8
  %152 = load i64, ptr %151, align 8
  %153 = icmp eq i32 %146, %136
  br i1 %153, label %154, label %204

154:                                              ; preds = %148
  %155 = tail call fastcc i32 @up_serde_int_yaml_find_colon(ptr noundef %150, i64 noundef %152)
  %156 = icmp slt i32 %155, 0
  br i1 %156, label %204, label %157

157:                                              ; preds = %154
  %158 = add nuw i64 %143, 1
  store i64 %158, ptr %6, align 8
  %159 = zext nneg i32 %155 to i64
  %160 = getelementptr inbounds i8, ptr %150, i64 %159
  %161 = icmp eq i32 %155, 0
  br i1 %161, label %168, label %162

162:                                              ; preds = %157, %166
  %163 = phi ptr [ %164, %166 ], [ %160, %157 ]
  %164 = getelementptr inbounds i8, ptr %163, i64 -1
  %165 = load i8, ptr %164, align 1
  switch i8 %165, label %168 [
    i8 32, label %166
    i8 9, label %166
  ]

166:                                              ; preds = %162, %162
  %167 = icmp ugt ptr %164, %150
  br i1 %167, label %162, label %168

168:                                              ; preds = %166, %162, %157
  %169 = phi ptr [ %160, %157 ], [ %163, %162 ], [ %164, %166 ]
  %170 = ptrtoint ptr %169 to i64
  %171 = ptrtoint ptr %150 to i64
  %172 = sub i64 %170, %171
  %173 = add i64 %172, 1
  %174 = tail call noalias ptr @malloc(i64 noundef %173)
  %175 = icmp eq ptr %174, null
  br i1 %175, label %181, label %176

176:                                              ; preds = %168
  %177 = icmp eq ptr %169, %150
  br i1 %177, label %179, label %178

178:                                              ; preds = %176
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %174, ptr align 1 %150, i64 %172, i1 false)
  br label %179

179:                                              ; preds = %178, %176
  %180 = getelementptr inbounds i8, ptr %174, i64 %172
  store i8 0, ptr %180, align 1
  br label %181

181:                                              ; preds = %168, %179
  %182 = xor i64 %159, -1
  %183 = add i64 %152, %182
  %184 = icmp eq i64 %183, 0
  br i1 %184, label %193, label %185

185:                                              ; preds = %181, %190
  %186 = phi ptr [ %188, %190 ], [ %160, %181 ]
  %187 = phi i64 [ %191, %190 ], [ %183, %181 ]
  %188 = getelementptr inbounds i8, ptr %186, i64 1
  %189 = load i8, ptr %188, align 1
  switch i8 %189, label %195 [
    i8 32, label %190
    i8 9, label %190
  ]

190:                                              ; preds = %185, %185
  %191 = add i64 %187, -1
  %192 = icmp eq i64 %191, 0
  br i1 %192, label %193, label %185

193:                                              ; preds = %190, %181
  %194 = tail call fastcc ptr @up_serde_int_yaml_parse_block(ptr noundef nonnull %0, i32 noundef %141, i32 noundef %41)
  br label %197

195:                                              ; preds = %185
  %196 = tail call fastcc ptr @up_serde_int_yaml_parse_scalar(ptr noundef nonnull %0, ptr noundef nonnull %188, i64 noundef %187)
  br label %197

197:                                              ; preds = %193, %195
  %198 = phi ptr [ %194, %193 ], [ %196, %195 ]
  tail call void @up_json_obj_set_node(ptr noundef %84, ptr noundef %174, ptr noundef %198)
  tail call void @free(ptr noundef %174)
  %199 = load i64, ptr %6, align 8
  %200 = load i64, ptr %8, align 8
  %201 = icmp ult i64 %199, %200
  br i1 %201, label %142, label %204

202:                                              ; preds = %81, %81, %81, %81, %77
  %203 = tail call fastcc ptr @up_serde_int_yaml_parse_scalar(ptr noundef nonnull %0, ptr noundef nonnull %68, i64 noundef %65)
  br label %204

204:                                              ; preds = %154, %148, %197, %142, %134, %74, %202
  %205 = phi ptr [ %76, %74 ], [ %203, %202 ], [ %84, %134 ], [ %84, %142 ], [ %84, %197 ], [ %84, %148 ], [ %84, %154 ]
  tail call void @up_json_arr_append(ptr noundef %35, ptr noundef %205)
  %206 = load i64, ptr %6, align 8
  %207 = load i64, ptr %8, align 8
  %208 = icmp ult i64 %206, %207
  br i1 %208, label %42, label %379

209:                                              ; preds = %31, %26, %20
  %210 = tail call fastcc i32 @up_serde_int_yaml_find_colon(ptr noundef %22, i64 noundef %24)
  %211 = icmp sgt i32 %210, -1
  br i1 %211, label %212, label %376

212:                                              ; preds = %209
  %213 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %214 = load i64, ptr %6, align 8
  %215 = load i64, ptr %8, align 8
  %216 = icmp ult i64 %214, %215
  br i1 %216, label %217, label %379

217:                                              ; preds = %212
  %218 = add nsw i32 %2, 1
  %219 = getelementptr inbounds %serde_UpSerdeYCtx, ptr %0, i64 0, i32 3
  br label %220

220:                                              ; preds = %217, %371
  %221 = phi i64 [ %215, %217 ], [ %374, %371 ]
  %222 = phi i64 [ %214, %217 ], [ %373, %371 ]
  %223 = load ptr, ptr %0, align 8
  %224 = getelementptr inbounds %serde_UpSerdeYLine, ptr %223, i64 %222
  %225 = load ptr, ptr %224, align 8
  %226 = getelementptr inbounds i8, ptr %224, i64 8
  %227 = load i64, ptr %226, align 8
  %228 = getelementptr inbounds i8, ptr %224, i64 16
  %229 = load i32, ptr %228, align 8
  %230 = icmp eq i32 %229, %16
  br i1 %230, label %231, label %379

231:                                              ; preds = %220
  %232 = tail call fastcc i32 @up_serde_int_yaml_find_colon(ptr noundef %225, i64 noundef %227)
  %233 = icmp slt i32 %232, 0
  br i1 %233, label %379, label %234

234:                                              ; preds = %231
  %235 = add nuw i64 %222, 1
  store i64 %235, ptr %6, align 8
  %236 = zext nneg i32 %232 to i64
  %237 = getelementptr inbounds i8, ptr %225, i64 %236
  %238 = icmp eq i32 %232, 0
  br i1 %238, label %245, label %239

239:                                              ; preds = %234, %243
  %240 = phi ptr [ %241, %243 ], [ %237, %234 ]
  %241 = getelementptr inbounds i8, ptr %240, i64 -1
  %242 = load i8, ptr %241, align 1
  switch i8 %242, label %245 [
    i8 32, label %243
    i8 9, label %243
  ]

243:                                              ; preds = %239, %239
  %244 = icmp ugt ptr %241, %225
  br i1 %244, label %239, label %245

245:                                              ; preds = %243, %239, %234
  %246 = phi ptr [ %237, %234 ], [ %240, %239 ], [ %241, %243 ]
  %247 = ptrtoint ptr %246 to i64
  %248 = ptrtoint ptr %225 to i64
  %249 = sub i64 %247, %248
  %250 = icmp sgt i64 %249, 1
  br i1 %250, label %251, label %267

251:                                              ; preds = %245
  %252 = load i8, ptr %225, align 1
  switch i8 %252, label %267 [
    i8 34, label %253
    i8 39, label %257
  ]

253:                                              ; preds = %251
  %254 = getelementptr inbounds i8, ptr %246, i64 -1
  %255 = load i8, ptr %254, align 1
  %256 = icmp eq i8 %255, 34
  br i1 %256, label %261, label %267

257:                                              ; preds = %251
  %258 = getelementptr inbounds i8, ptr %246, i64 -1
  %259 = load i8, ptr %258, align 1
  %260 = icmp eq i8 %259, 39
  br i1 %260, label %261, label %267

261:                                              ; preds = %257, %253
  %262 = getelementptr inbounds i8, ptr %225, i64 1
  %263 = getelementptr inbounds i8, ptr %246, i64 -1
  %264 = ptrtoint ptr %263 to i64
  %265 = ptrtoint ptr %262 to i64
  %266 = sub i64 %264, %265
  br label %267

267:                                              ; preds = %251, %253, %261, %257, %245
  %268 = phi i64 [ %249, %251 ], [ %249, %253 ], [ %266, %261 ], [ %249, %257 ], [ %249, %245 ]
  %269 = phi ptr [ %225, %251 ], [ %225, %253 ], [ %262, %261 ], [ %225, %257 ], [ %225, %245 ]
  %270 = phi ptr [ %246, %251 ], [ %246, %253 ], [ %263, %261 ], [ %246, %257 ], [ %246, %245 ]
  %271 = add i64 %268, 1
  %272 = tail call noalias ptr @malloc(i64 noundef %271)
  %273 = icmp eq ptr %272, null
  br i1 %273, label %279, label %274

274:                                              ; preds = %267
  %275 = icmp eq ptr %270, %269
  br i1 %275, label %277, label %276

276:                                              ; preds = %274
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %272, ptr align 1 %269, i64 %268, i1 false)
  br label %277

277:                                              ; preds = %276, %274
  %278 = getelementptr inbounds i8, ptr %272, i64 %268
  store i8 0, ptr %278, align 1
  br label %279

279:                                              ; preds = %267, %277
  %280 = xor i64 %236, -1
  %281 = add i64 %227, %280
  %282 = icmp eq i64 %281, 0
  br i1 %282, label %317, label %283

283:                                              ; preds = %279, %288
  %284 = phi i64 [ %289, %288 ], [ %281, %279 ]
  %285 = phi ptr [ %286, %288 ], [ %237, %279 ]
  %286 = getelementptr inbounds i8, ptr %285, i64 1
  %287 = load i8, ptr %286, align 1
  switch i8 %287, label %291 [
    i8 32, label %288
    i8 9, label %288
    i8 35, label %317
  ]

288:                                              ; preds = %283, %283
  %289 = add i64 %284, -1
  %290 = icmp eq i64 %289, 0
  br i1 %290, label %317, label %283

291:                                              ; preds = %283
  %292 = icmp eq i64 %284, 1
  br i1 %292, label %351, label %293

293:                                              ; preds = %291
  %294 = icmp eq i8 %287, 38
  br i1 %294, label %295, label %315

295:                                              ; preds = %293, %299
  %296 = phi i64 [ %300, %299 ], [ 1, %293 ]
  %297 = getelementptr inbounds i8, ptr %286, i64 %296
  %298 = load i8, ptr %297, align 1
  switch i8 %298, label %299 [
    i8 32, label %302
    i8 9, label %302
  ]

299:                                              ; preds = %295
  %300 = add nuw i64 %296, 1
  %301 = icmp eq i64 %300, %284
  br i1 %301, label %302, label %295

302:                                              ; preds = %299, %295, %295
  %303 = phi i64 [ %284, %299 ], [ %296, %295 ], [ %296, %295 ]
  %304 = icmp eq i64 %303, %284
  br i1 %304, label %305, label %315

305:                                              ; preds = %302
  %306 = getelementptr inbounds i8, ptr %285, i64 2
  %307 = add i64 %284, -1
  %308 = tail call noalias ptr @malloc(i64 noundef %284)
  %309 = icmp eq ptr %308, null
  br i1 %309, label %317, label %310

310:                                              ; preds = %305
  %311 = icmp eq i64 %307, 0
  br i1 %311, label %313, label %312

312:                                              ; preds = %310
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %308, ptr nonnull align 1 %306, i64 %307, i1 false)
  br label %313

313:                                              ; preds = %312, %310
  %314 = getelementptr inbounds i8, ptr %308, i64 %307
  store i8 0, ptr %314, align 1
  br label %317

315:                                              ; preds = %302, %293
  %316 = icmp eq i64 %284, 2
  br i1 %316, label %352, label %360

317:                                              ; preds = %288, %283, %279, %313, %305
  %318 = phi ptr [ %308, %313 ], [ null, %305 ], [ null, %279 ], [ null, %283 ], [ null, %288 ]
  %319 = icmp ult i64 %235, %221
  br i1 %319, label %320, label %349

320:                                              ; preds = %317
  %321 = getelementptr inbounds %serde_UpSerdeYLine, ptr %223, i64 %235
  %322 = getelementptr inbounds %serde_UpSerdeYLine, ptr %223, i64 %235, i32 2
  %323 = load i32, ptr %322, align 8
  %324 = icmp slt i32 %323, %16
  br i1 %324, label %349, label %325

325:                                              ; preds = %320
  %326 = getelementptr inbounds %serde_UpSerdeYLine, ptr %223, i64 %235, i32 1
  %327 = load i64, ptr %326, align 8
  %328 = icmp eq i64 %327, 0
  br i1 %328, label %339, label %329

329:                                              ; preds = %325
  %330 = load ptr, ptr %321, align 8
  %331 = load i8, ptr %330, align 1
  %332 = icmp eq i8 %331, 45
  br i1 %332, label %333, label %339

333:                                              ; preds = %329
  %334 = icmp eq i64 %327, 1
  br i1 %334, label %339, label %335

335:                                              ; preds = %333
  %336 = getelementptr inbounds i8, ptr %330, i64 1
  %337 = load i8, ptr %336, align 1
  %338 = icmp eq i8 %337, 32
  br label %339

339:                                              ; preds = %333, %335, %329, %325
  %340 = phi i1 [ false, %329 ], [ false, %325 ], [ true, %333 ], [ %338, %335 ]
  %341 = icmp sgt i32 %323, %16
  %342 = icmp eq i32 %323, %16
  %343 = select i1 %342, i1 %340, i1 false
  %344 = select i1 %341, i1 true, i1 %343
  br i1 %344, label %345, label %347

345:                                              ; preds = %339
  %346 = tail call fastcc ptr @up_serde_int_yaml_parse_block(ptr noundef nonnull %0, i32 noundef %323, i32 noundef %218)
  br label %362

347:                                              ; preds = %339
  %348 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %362

349:                                              ; preds = %320, %317
  %350 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %362

351:                                              ; preds = %291
  switch i8 %287, label %360 [
    i8 124, label %356
    i8 62, label %356
  ]

352:                                              ; preds = %315
  switch i8 %287, label %360 [
    i8 124, label %353
    i8 62, label %353
  ]

353:                                              ; preds = %352, %352
  %354 = getelementptr inbounds i8, ptr %285, i64 2
  %355 = load i8, ptr %354, align 1
  switch i8 %355, label %360 [
    i8 45, label %356
    i8 43, label %356
  ]

356:                                              ; preds = %353, %353, %351, %351
  %357 = icmp eq i8 %287, 62
  %358 = zext i1 %357 to i32
  %359 = tail call fastcc ptr @up_serde_int_yaml_read_block_scalar(ptr noundef nonnull %0, i32 noundef %16, i32 noundef %358)
  br label %371

360:                                              ; preds = %315, %351, %353, %352
  %361 = tail call fastcc ptr @up_serde_int_yaml_parse_scalar(ptr noundef nonnull %0, ptr noundef nonnull %286, i64 noundef %284)
  br label %371

362:                                              ; preds = %345, %347, %349
  %363 = phi ptr [ %350, %349 ], [ %346, %345 ], [ %348, %347 ]
  %364 = icmp eq ptr %318, null
  br i1 %364, label %371, label %365

365:                                              ; preds = %362
  %366 = load ptr, ptr %219, align 8
  %367 = icmp eq ptr %366, null
  br i1 %367, label %370, label %368

368:                                              ; preds = %365
  %369 = tail call ptr @up_json_clone_node(ptr noundef %363)
  tail call void @up_json_obj_set_node(ptr noundef nonnull %366, ptr noundef nonnull %318, ptr noundef %369)
  br label %370

370:                                              ; preds = %368, %365
  tail call void @free(ptr noundef nonnull %318)
  br label %371

371:                                              ; preds = %360, %356, %362, %370
  %372 = phi ptr [ %363, %370 ], [ %363, %362 ], [ %361, %360 ], [ %359, %356 ]
  tail call void @up_json_obj_set_node(ptr noundef %213, ptr noundef %272, ptr noundef %372)
  tail call void @free(ptr noundef %272)
  %373 = load i64, ptr %6, align 8
  %374 = load i64, ptr %8, align 8
  %375 = icmp ult i64 %373, %374
  br i1 %375, label %220, label %379

376:                                              ; preds = %209
  %377 = add nuw i64 %7, 1
  store i64 %377, ptr %6, align 8
  %378 = tail call fastcc ptr @up_serde_int_yaml_parse_scalar(ptr noundef nonnull %0, ptr noundef %22, i64 noundef %24)
  br label %379

379:                                              ; preds = %204, %42, %59, %54, %371, %220, %231, %34, %212, %18, %376, %11
  %380 = phi ptr [ %12, %11 ], [ %19, %18 ], [ %378, %376 ], [ %213, %212 ], [ %35, %34 ], [ %213, %231 ], [ %213, %220 ], [ %213, %371 ], [ %35, %54 ], [ %35, %59 ], [ %35, %42 ], [ %35, %204 ]
  ret ptr %380
}

; Function Attrs: nounwind optsize
define internal ptr @up_serde_yaml_stringify(i64 noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = tail call ptr @up_json_node_of(i64 noundef %0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  call fastcc void @up_serde_int_yaml_write(ptr noundef nonnull %2, ptr noundef %3, i32 noundef 0)
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 10)
  %4 = load ptr, ptr %2, align 8
  %5 = icmp eq ptr %4, null
  %6 = select i1 %5, ptr @.serde_str, ptr %4
  %7 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %8 = load i64, ptr %7, align 8
  %9 = call ptr @up_str_copy_scope(ptr noundef nonnull %6, i64 noundef %8)
  %10 = load ptr, ptr %2, align 8
  call void @free(ptr noundef %10)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %9
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_yaml_write(ptr noundef %0, ptr noundef readonly %1, i32 noundef %2) unnamed_addr {
  %4 = alloca [32 x i8], align 16
  %5 = alloca [64 x i8], align 16
  %_sd_d0 = load i32, ptr @up_g_serde_enc_depth, align 4
  %_sd_ov = icmp sge i32 %_sd_d0, 128
  br i1 %_sd_ov, label %_sd_bail, label %_sd_go

_sd_bail:
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.41, i64 noundef 4)
  ret void

_sd_go:
  %_sd_d1 = add nsw i32 %_sd_d0, 1
  store i32 %_sd_d1, ptr @up_g_serde_enc_depth, align 4
  %6 = icmp eq ptr %1, null
  br i1 %6, label %9, label %7

7:                                                ; preds = %3
  %8 = load i8, ptr %1, align 8
  switch i8 %8, label %116 [
    i8 1, label %9
    i8 2, label %10
    i8 3, label %16
    i8 4, label %21
    i8 5, label %26
    i8 6, label %29
    i8 7, label %70
  ]

9:                                                ; preds = %7, %3
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.41, i64 noundef 4)
  br label %116

10:                                               ; preds = %7
  %11 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 1
  %12 = load i8, ptr %11, align 1
  %13 = icmp eq i8 %12, 0
  %14 = select i1 %13, ptr @.serde_str.12, ptr @.serde_str.11
  %15 = select i1 %13, i64 5, i64 4
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %14, i64 noundef %15)
  br label %116

16:                                               ; preds = %7
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %4)
  %17 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 2
  %18 = load i64, ptr %17, align 8
  %19 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %4, i64 noundef 32, ptr noundef nonnull @.serde_str.9, i64 noundef %18)
  %20 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %4)
  call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %4, i64 noundef %20)
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %4)
  br label %116

21:                                               ; preds = %7
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull %5)
  %22 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 3
  %23 = load double, ptr %22, align 8
  %24 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %5, i64 noundef 64, ptr noundef nonnull @.serde_str.10, double noundef %23)
  %25 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %5)
  call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %5, i64 noundef %25)
  call void @llvm.lifetime.end.p0(i64 64, ptr nonnull %5)
  br label %116

26:                                               ; preds = %7
  %27 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 4
  %28 = load ptr, ptr %27, align 8
  tail call fastcc void @up_serde_int_yaml_write_str(ptr noundef %0, ptr noundef %28)
  br label %116

29:                                               ; preds = %7
  %30 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 7
  %31 = load i64, ptr %30, align 8
  %32 = icmp eq i64 %31, 0
  br i1 %32, label %41, label %33

33:                                               ; preds = %29
  %34 = icmp sgt i64 %31, 0
  br i1 %34, label %35, label %116

35:                                               ; preds = %33
  %36 = icmp sgt i32 %2, 0
  %37 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 6
  %38 = add i32 %2, 2
  %39 = icmp sgt i32 %2, -2
  %40 = tail call i32 @llvm.smax.i32(i32 %38, i32 1)
  br label %42

41:                                               ; preds = %29
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.64, i64 noundef 2)
  br label %116

42:                                               ; preds = %35, %66
  %43 = phi i64 [ 0, %35 ], [ %67, %66 ]
  %44 = icmp eq i64 %43, 0
  br i1 %44, label %50, label %45

45:                                               ; preds = %42
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 10)
  br i1 %36, label %46, label %50

46:                                               ; preds = %45, %46
  %47 = phi i32 [ %48, %46 ], [ 0, %45 ]
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 32)
  %48 = add nuw nsw i32 %47, 1
  %49 = icmp eq i32 %48, %2
  br i1 %49, label %50, label %46

50:                                               ; preds = %46, %45, %42
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.65, i64 noundef 2)
  %51 = load ptr, ptr %37, align 8
  %52 = getelementptr inbounds ptr, ptr %51, i64 %43
  %53 = load ptr, ptr %52, align 8
  %54 = load i8, ptr %53, align 8
  %55 = and i8 %54, -2
  %56 = icmp eq i8 %55, 6
  br i1 %56, label %57, label %66

57:                                               ; preds = %50
  %58 = getelementptr inbounds %serde_UpSerdeJNode, ptr %53, i64 0, i32 7
  %59 = load i64, ptr %58, align 8
  %60 = icmp sgt i64 %59, 0
  br i1 %60, label %61, label %66

61:                                               ; preds = %57
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 10)
  br i1 %39, label %62, label %66

62:                                               ; preds = %61, %62
  %63 = phi i32 [ %64, %62 ], [ 0, %61 ]
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 32)
  %64 = add nuw nsw i32 %63, 1
  %65 = icmp eq i32 %64, %40
  br i1 %65, label %66, label %62

66:                                               ; preds = %62, %57, %50, %61
  tail call fastcc void @up_serde_int_yaml_write(ptr noundef %0, ptr noundef nonnull %53, i32 noundef %38)
  %67 = add nuw nsw i64 %43, 1
  %68 = load i64, ptr %30, align 8
  %69 = icmp slt i64 %67, %68
  br i1 %69, label %42, label %116

70:                                               ; preds = %7
  %71 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 7
  %72 = load i64, ptr %71, align 8
  %73 = icmp eq i64 %72, 0
  br i1 %73, label %83, label %74

74:                                               ; preds = %70
  %75 = icmp sgt i64 %72, 0
  br i1 %75, label %76, label %116

76:                                               ; preds = %74
  %77 = icmp sgt i32 %2, 0
  %78 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 5
  %79 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 6
  %80 = add i32 %2, 2
  %81 = icmp sgt i32 %2, -2
  %82 = tail call i32 @llvm.smax.i32(i32 %80, i32 1)
  br label %84

83:                                               ; preds = %70
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.66, i64 noundef 2)
  br label %116

84:                                               ; preds = %76, %112
  %85 = phi i64 [ 0, %76 ], [ %113, %112 ]
  %86 = icmp eq i64 %85, 0
  br i1 %86, label %92, label %87

87:                                               ; preds = %84
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 10)
  br i1 %77, label %88, label %92

88:                                               ; preds = %87, %88
  %89 = phi i32 [ %90, %88 ], [ 0, %87 ]
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 32)
  %90 = add nuw nsw i32 %89, 1
  %91 = icmp eq i32 %90, %2
  br i1 %91, label %92, label %88

92:                                               ; preds = %88, %87, %84
  %93 = load ptr, ptr %78, align 8
  %94 = getelementptr inbounds ptr, ptr %93, i64 %85
  %95 = load ptr, ptr %94, align 8
  tail call fastcc void @up_serde_int_yaml_write_str(ptr noundef %0, ptr noundef %95)
  %96 = load ptr, ptr %79, align 8
  %97 = getelementptr inbounds ptr, ptr %96, i64 %85
  %98 = load ptr, ptr %97, align 8
  %99 = load i8, ptr %98, align 8
  %100 = and i8 %99, -2
  %101 = icmp eq i8 %100, 6
  br i1 %101, label %102, label %111

102:                                              ; preds = %92
  %103 = getelementptr inbounds %serde_UpSerdeJNode, ptr %98, i64 0, i32 7
  %104 = load i64, ptr %103, align 8
  %105 = icmp sgt i64 %104, 0
  br i1 %105, label %106, label %111

106:                                              ; preds = %102
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.67, i64 noundef 2)
  br i1 %81, label %107, label %112

107:                                              ; preds = %106, %107
  %108 = phi i32 [ %109, %107 ], [ 0, %106 ]
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 32)
  %109 = add nuw nsw i32 %108, 1
  %110 = icmp eq i32 %109, %82
  br i1 %110, label %112, label %107

111:                                              ; preds = %92, %102
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.68, i64 noundef 2)
  br label %112

112:                                              ; preds = %107, %106, %111
  tail call fastcc void @up_serde_int_yaml_write(ptr noundef %0, ptr noundef nonnull %98, i32 noundef %80)
  %113 = add nuw nsw i64 %85, 1
  %114 = load i64, ptr %71, align 8
  %115 = icmp slt i64 %113, %114
  br i1 %115, label %84, label %116

116:                                              ; preds = %112, %66, %74, %33, %7, %9, %10, %16, %21, %26, %41, %83
  store i32 %_sd_d0, ptr @up_g_serde_enc_depth, align 4
  ret void
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_msgpack_encode(i64 noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = tail call ptr @up_json_node_of(i64 noundef %0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  call fastcc void @up_serde_int_mp_enc_node(ptr noundef nonnull %2, ptr noundef %3)
  %4 = load ptr, ptr %2, align 8
  %5 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i64 @up_serde_int_bytes_from(ptr noundef %4, i64 noundef %6)
  %8 = load ptr, ptr %2, align 8
  call void @free(ptr noundef %8)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %7
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_mp_enc_node(ptr noundef %0, ptr noundef readonly %1) unnamed_addr {
  %_sd_d0 = load i32, ptr @up_g_serde_enc_depth, align 4
  %_sd_ov = icmp sge i32 %_sd_d0, 128
  br i1 %_sd_ov, label %_sd_bail, label %_sd_go

_sd_bail:
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -64)
  ret void

_sd_go:
  %_sd_d1 = add nsw i32 %_sd_d0, 1
  store i32 %_sd_d1, ptr @up_g_serde_enc_depth, align 4
  %3 = icmp eq ptr %1, null
  br i1 %3, label %6, label %4

4:                                                ; preds = %2
  %5 = load i8, ptr %1, align 8
  switch i8 %5, label %119 [
    i8 1, label %6
    i8 2, label %7
    i8 3, label %12
    i8 4, label %50
    i8 5, label %56
    i8 6, label %62
    i8 7, label %88
  ]

6:                                                ; preds = %4, %2
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -64)
  br label %119

7:                                                ; preds = %4
  %8 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 1
  %9 = load i8, ptr %8, align 1
  %10 = icmp eq i8 %9, 0
  %11 = select i1 %10, i8 -62, i8 -61
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %11)
  br label %119

12:                                               ; preds = %4
  %13 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 2
  %14 = load i64, ptr %13, align 8
  %15 = icmp sgt i64 %14, -1
  br i1 %15, label %16, label %33

16:                                               ; preds = %12
  %17 = icmp ult i64 %14, 128
  br i1 %17, label %18, label %20

18:                                               ; preds = %16
  %19 = trunc i64 %14 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %19)
  br label %119

20:                                               ; preds = %16
  %21 = icmp ult i64 %14, 256
  br i1 %21, label %22, label %24

22:                                               ; preds = %20
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -52)
  %23 = trunc i64 %14 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %23)
  br label %119

24:                                               ; preds = %20
  %25 = icmp ult i64 %14, 65536
  br i1 %25, label %26, label %28

26:                                               ; preds = %24
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -51)
  %27 = trunc i64 %14 to i16
  tail call fastcc void @up_serde_int_be16(ptr noundef %0, i16 noundef zeroext %27)
  br label %119

28:                                               ; preds = %24
  %29 = icmp ult i64 %14, 4294967296
  br i1 %29, label %30, label %32

30:                                               ; preds = %28
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -50)
  %31 = trunc i64 %14 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %31)
  br label %119

32:                                               ; preds = %28
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -49)
  tail call fastcc void @up_serde_int_be64(ptr noundef %0, i64 noundef %14)
  br label %119

33:                                               ; preds = %12
  %34 = icmp ugt i64 %14, -33
  br i1 %34, label %35, label %37

35:                                               ; preds = %33
  %36 = trunc i64 %14 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %36)
  br label %119

37:                                               ; preds = %33
  %38 = icmp ugt i64 %14, -129
  br i1 %38, label %39, label %41

39:                                               ; preds = %37
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -48)
  %40 = trunc i64 %14 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %40)
  br label %119

41:                                               ; preds = %37
  %42 = icmp ugt i64 %14, -32769
  br i1 %42, label %43, label %45

43:                                               ; preds = %41
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -47)
  %44 = trunc i64 %14 to i16
  tail call fastcc void @up_serde_int_be16(ptr noundef %0, i16 noundef zeroext %44)
  br label %119

45:                                               ; preds = %41
  %46 = icmp ugt i64 %14, -2147483649
  br i1 %46, label %47, label %49

47:                                               ; preds = %45
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -46)
  %48 = trunc i64 %14 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %48)
  br label %119

49:                                               ; preds = %45
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -45)
  tail call fastcc void @up_serde_int_be64(ptr noundef %0, i64 noundef %14)
  br label %119

50:                                               ; preds = %4
  %51 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 3
  %52 = load i64, ptr %51, align 8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -53)
  %53 = lshr i64 %52, 32
  %54 = trunc i64 %53 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %54)
  %55 = trunc i64 %52 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %55)
  br label %119

56:                                               ; preds = %4
  %57 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 4
  %58 = load ptr, ptr %57, align 8
  %59 = icmp eq ptr %58, null
  %60 = select i1 %59, ptr @.serde_str, ptr %58
  %61 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %60)
  tail call fastcc void @up_serde_int_mp_enc_str(ptr noundef %0, ptr noundef nonnull %60, i64 noundef %61)
  br label %119

62:                                               ; preds = %4
  %63 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 7
  %64 = load i64, ptr %63, align 8
  %65 = icmp ult i64 %64, 16
  br i1 %65, label %66, label %69

66:                                               ; preds = %62
  %67 = trunc i64 %64 to i8
  %68 = or disjoint i8 %67, -112
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %68)
  br label %75

69:                                               ; preds = %62
  %70 = icmp ult i64 %64, 65536
  br i1 %70, label %71, label %73

71:                                               ; preds = %69
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -36)
  %72 = trunc i64 %64 to i16
  tail call fastcc void @up_serde_int_be16(ptr noundef %0, i16 noundef zeroext %72)
  br label %75

73:                                               ; preds = %69
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -35)
  %74 = trunc i64 %64 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %74)
  br label %75

75:                                               ; preds = %71, %73, %66
  %76 = load i64, ptr %63, align 8
  %77 = icmp sgt i64 %76, 0
  br i1 %77, label %78, label %119

78:                                               ; preds = %75
  %79 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 6
  br label %80

80:                                               ; preds = %78, %80
  %81 = phi i64 [ 0, %78 ], [ %85, %80 ]
  %82 = load ptr, ptr %79, align 8
  %83 = getelementptr inbounds ptr, ptr %82, i64 %81
  %84 = load ptr, ptr %83, align 8
  tail call fastcc void @up_serde_int_mp_enc_node(ptr noundef %0, ptr noundef %84)
  %85 = add nuw nsw i64 %81, 1
  %86 = load i64, ptr %63, align 8
  %87 = icmp slt i64 %85, %86
  br i1 %87, label %80, label %119

88:                                               ; preds = %4
  %89 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 7
  %90 = load i64, ptr %89, align 8
  %91 = icmp ult i64 %90, 16
  br i1 %91, label %92, label %95

92:                                               ; preds = %88
  %93 = trunc i64 %90 to i8
  %94 = or disjoint i8 %93, -128
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %94)
  br label %101

95:                                               ; preds = %88
  %96 = icmp ult i64 %90, 65536
  br i1 %96, label %97, label %99

97:                                               ; preds = %95
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -34)
  %98 = trunc i64 %90 to i16
  tail call fastcc void @up_serde_int_be16(ptr noundef %0, i16 noundef zeroext %98)
  br label %101

99:                                               ; preds = %95
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -33)
  %100 = trunc i64 %90 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %100)
  br label %101

101:                                              ; preds = %97, %99, %92
  %102 = load i64, ptr %89, align 8
  %103 = icmp sgt i64 %102, 0
  br i1 %103, label %104, label %119

104:                                              ; preds = %101
  %105 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 5
  %106 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 6
  br label %107

107:                                              ; preds = %104, %107
  %108 = phi i64 [ 0, %104 ], [ %116, %107 ]
  %109 = load ptr, ptr %105, align 8
  %110 = getelementptr inbounds ptr, ptr %109, i64 %108
  %111 = load ptr, ptr %110, align 8
  %112 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %111)
  tail call fastcc void @up_serde_int_mp_enc_str(ptr noundef %0, ptr noundef %111, i64 noundef %112)
  %113 = load ptr, ptr %106, align 8
  %114 = getelementptr inbounds ptr, ptr %113, i64 %108
  %115 = load ptr, ptr %114, align 8
  tail call fastcc void @up_serde_int_mp_enc_node(ptr noundef %0, ptr noundef %115)
  %116 = add nuw nsw i64 %108, 1
  %117 = load i64, ptr %89, align 8
  %118 = icmp slt i64 %116, %117
  br i1 %118, label %107, label %119

119:                                              ; preds = %107, %80, %101, %75, %4, %22, %30, %32, %26, %18, %39, %47, %49, %43, %35, %6, %7, %50, %56
  store i32 %_sd_d0, ptr @up_g_serde_enc_depth, align 4
  ret void
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_msgpack_decode(i64 noundef %0) unnamed_addr {
  %2 = alloca i64, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %2)
  store i64 0, ptr %2, align 8
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %serde_UpSerdeBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc ptr @up_serde_int_mp_dec_node(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2, i32 noundef 0)
  %8 = icmp eq ptr %7, null
  br i1 %8, label %9, label %10

9:                                                ; preds = %1
  call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.27, i32 noundef 0, i32 noundef 0)
  br label %12

10:                                               ; preds = %1
  %11 = call i64 @up_json_wrap(ptr noundef nonnull %7, i8 noundef signext 1)
  br label %12

12:                                               ; preds = %10, %9
  %13 = phi i64 [ %11, %10 ], [ 0, %9 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %2)
  ret i64 %13
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_mp_dec_node(ptr noundef %0, i64 noundef %1, ptr noundef %2, i32 noundef %3) unnamed_addr {
  %5 = icmp sgt i32 %3, 128
  br i1 %5, label %419, label %6

6:                                                ; preds = %4
  %7 = load i64, ptr %2, align 8
  %8 = icmp ult i64 %7, %1
  br i1 %8, label %9, label %419

9:                                                ; preds = %6
  %10 = add nuw i64 %7, 1
  store i64 %10, ptr %2, align 8
  %11 = getelementptr inbounds i8, ptr %0, i64 %7
  %12 = load i8, ptr %11, align 1
  %13 = zext i8 %12 to i32
  %14 = icmp sgt i8 %12, -1
  br i1 %14, label %15, label %19

15:                                               ; preds = %9
  %16 = zext nneg i8 %12 to i64
  %17 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %18 = getelementptr inbounds %serde_UpSerdeJNode, ptr %17, i64 0, i32 2
  store i64 %16, ptr %18, align 8
  br label %419

19:                                               ; preds = %9
  %20 = icmp ugt i8 %12, -33
  br i1 %20, label %21, label %25

21:                                               ; preds = %19
  %22 = sext i8 %12 to i64
  %23 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %24 = getelementptr inbounds %serde_UpSerdeJNode, ptr %23, i64 0, i32 2
  store i64 %22, ptr %24, align 8
  br label %419

25:                                               ; preds = %19
  %26 = and i32 %13, 224
  %27 = icmp eq i32 %26, 160
  br i1 %27, label %28, label %38

28:                                               ; preds = %25
  %29 = and i32 %13, 31
  %30 = zext nneg i32 %29 to i64
  %31 = add i64 %10, %30
  %32 = icmp ugt i64 %31, %1
  br i1 %32, label %419, label %33

33:                                               ; preds = %28
  %34 = getelementptr inbounds i8, ptr %0, i64 %10
  %35 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %34, i64 noundef %30)
  %36 = load i64, ptr %2, align 8
  %37 = add i64 %36, %30
  store i64 %37, ptr %2, align 8
  br label %419

38:                                               ; preds = %25
  %39 = and i8 %12, -16
  switch i8 %39, label %86 [
    i8 -112, label %40
    i8 -128, label %55
  ]

40:                                               ; preds = %38
  %41 = and i32 %13, 15
  %42 = zext nneg i32 %41 to i64
  %43 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  %44 = icmp eq i32 %41, 0
  br i1 %44, label %419, label %45

45:                                               ; preds = %40
  %46 = add nsw i32 %3, 1
  br label %47

47:                                               ; preds = %45, %52
  %48 = phi i64 [ 0, %45 ], [ %53, %52 ]
  %49 = tail call fastcc ptr @up_serde_int_mp_dec_node(ptr noundef %0, i64 noundef %1, ptr noundef nonnull %2, i32 noundef %46)
  %50 = icmp eq ptr %49, null
  br i1 %50, label %51, label %52

51:                                               ; preds = %47
  tail call void @up_json_free_node(ptr noundef %43)
  br label %419

52:                                               ; preds = %47
  tail call void @up_json_arr_append(ptr noundef %43, ptr noundef nonnull %49)
  %53 = add nuw nsw i64 %48, 1
  %54 = icmp eq i64 %53, %42
  br i1 %54, label %419, label %47

55:                                               ; preds = %38
  %56 = and i32 %13, 15
  %57 = zext nneg i32 %56 to i64
  %58 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %59 = icmp eq i32 %56, 0
  br i1 %59, label %419, label %60

60:                                               ; preds = %55
  %61 = add nsw i32 %3, 1
  br label %62

62:                                               ; preds = %60, %82
  %63 = phi i64 [ 0, %60 ], [ %84, %82 ]
  %64 = tail call fastcc ptr @up_serde_int_mp_dec_node(ptr noundef %0, i64 noundef %1, ptr noundef nonnull %2, i32 noundef %61)
  %65 = tail call fastcc ptr @up_serde_int_mp_dec_node(ptr noundef %0, i64 noundef %1, ptr noundef nonnull %2, i32 noundef %61)
  %66 = icmp ne ptr %64, null
  %67 = icmp ne ptr %65, null
  %68 = select i1 %66, i1 %67, i1 false
  br i1 %68, label %73, label %69

69:                                               ; preds = %62
  br i1 %66, label %70, label %71

70:                                               ; preds = %69
  tail call void @up_json_free_node(ptr noundef nonnull %64)
  br label %71

71:                                               ; preds = %70, %69
  br i1 %67, label %72, label %81

72:                                               ; preds = %71
  tail call void @up_json_free_node(ptr noundef nonnull %65)
  br label %81

73:                                               ; preds = %62
  %74 = load i8, ptr %64, align 8
  %75 = icmp eq i8 %74, 5
  br i1 %75, label %76, label %82

76:                                               ; preds = %73
  %77 = getelementptr inbounds %serde_UpSerdeJNode, ptr %64, i64 0, i32 4
  %78 = load ptr, ptr %77, align 8
  %79 = icmp eq ptr %78, null
  %80 = select i1 %79, ptr @.serde_str, ptr %78
  br label %82

81:                                               ; preds = %71, %72
  tail call void @up_json_free_node(ptr noundef %58)
  br label %419

82:                                               ; preds = %73, %76
  %83 = phi ptr [ @.serde_str, %73 ], [ %80, %76 ]
  tail call void @up_json_obj_set_node(ptr noundef %58, ptr noundef nonnull %83, ptr noundef nonnull %65)
  tail call void @up_json_free_node(ptr noundef nonnull %64)
  %84 = add nuw nsw i64 %63, 1
  %85 = icmp eq i64 %84, %57
  br i1 %85, label %419, label %62

86:                                               ; preds = %38
  switch i8 %12, label %303 [
    i8 -64, label %87
    i8 -62, label %89
    i8 -61, label %92
    i8 -54, label %95
    i8 -53, label %121
    i8 -52, label %129
    i8 -51, label %138
    i8 -50, label %152
    i8 -49, label %176
    i8 -48, label %184
    i8 -47, label %193
    i8 -46, label %208
    i8 -45, label %233
    i8 -39, label %241
    i8 -60, label %241
    i8 -38, label %255
    i8 -59, label %255
    i8 -37, label %274
    i8 -58, label %274
  ]

87:                                               ; preds = %86
  %88 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %419

89:                                               ; preds = %86
  %90 = tail call ptr @up_json_alloc_node(i8 noundef signext 2)
  %91 = getelementptr inbounds %serde_UpSerdeJNode, ptr %90, i64 0, i32 1
  store i8 0, ptr %91, align 1
  br label %419

92:                                               ; preds = %86
  %93 = tail call ptr @up_json_alloc_node(i8 noundef signext 2)
  %94 = getelementptr inbounds %serde_UpSerdeJNode, ptr %93, i64 0, i32 1
  store i8 1, ptr %94, align 1
  br label %419

95:                                               ; preds = %86
  %96 = add i64 %7, 5
  %97 = icmp ugt i64 %96, %1
  br i1 %97, label %419, label %98

98:                                               ; preds = %95
  %99 = getelementptr inbounds i8, ptr %0, i64 %10
  %100 = load i8, ptr %99, align 1
  %101 = zext i8 %100 to i32
  %102 = shl nuw i32 %101, 24
  %103 = getelementptr inbounds i8, ptr %99, i64 1
  %104 = load i8, ptr %103, align 1
  %105 = zext i8 %104 to i32
  %106 = shl nuw nsw i32 %105, 16
  %107 = or disjoint i32 %106, %102
  %108 = getelementptr inbounds i8, ptr %99, i64 2
  %109 = load i8, ptr %108, align 1
  %110 = zext i8 %109 to i32
  %111 = shl nuw nsw i32 %110, 8
  %112 = or disjoint i32 %107, %111
  %113 = getelementptr inbounds i8, ptr %99, i64 3
  %114 = load i8, ptr %113, align 1
  %115 = zext i8 %114 to i32
  %116 = or disjoint i32 %112, %115
  store i64 %96, ptr %2, align 8
  %117 = bitcast i32 %116 to float
  %118 = fpext float %117 to double
  %119 = tail call ptr @up_json_alloc_node(i8 noundef signext 4)
  %120 = getelementptr inbounds %serde_UpSerdeJNode, ptr %119, i64 0, i32 3
  store double %118, ptr %120, align 8
  br label %419

121:                                              ; preds = %86
  %122 = add i64 %7, 9
  %123 = icmp ugt i64 %122, %1
  br i1 %123, label %419, label %124

124:                                              ; preds = %121
  %125 = getelementptr inbounds i8, ptr %0, i64 %10
  %126 = tail call fastcc i64 @up_serde_int_rd_be64(ptr noundef nonnull %125)
  store i64 %122, ptr %2, align 8
  %127 = tail call ptr @up_json_alloc_node(i8 noundef signext 4)
  %128 = getelementptr inbounds %serde_UpSerdeJNode, ptr %127, i64 0, i32 3
  store i64 %126, ptr %128, align 8
  br label %419

129:                                              ; preds = %86
  %130 = add i64 %7, 2
  %131 = icmp ugt i64 %130, %1
  br i1 %131, label %419, label %132

132:                                              ; preds = %129
  store i64 %130, ptr %2, align 8
  %133 = getelementptr inbounds i8, ptr %0, i64 %10
  %134 = load i8, ptr %133, align 1
  %135 = zext i8 %134 to i64
  %136 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %137 = getelementptr inbounds %serde_UpSerdeJNode, ptr %136, i64 0, i32 2
  store i64 %135, ptr %137, align 8
  br label %419

138:                                              ; preds = %86
  %139 = add i64 %7, 3
  %140 = icmp ugt i64 %139, %1
  br i1 %140, label %419, label %141

141:                                              ; preds = %138
  %142 = getelementptr inbounds i8, ptr %0, i64 %10
  %143 = load i8, ptr %142, align 1
  %144 = zext i8 %143 to i64
  %145 = shl nuw nsw i64 %144, 8
  %146 = getelementptr inbounds i8, ptr %142, i64 1
  %147 = load i8, ptr %146, align 1
  %148 = zext i8 %147 to i64
  %149 = or disjoint i64 %145, %148
  store i64 %139, ptr %2, align 8
  %150 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %151 = getelementptr inbounds %serde_UpSerdeJNode, ptr %150, i64 0, i32 2
  store i64 %149, ptr %151, align 8
  br label %419

152:                                              ; preds = %86
  %153 = add i64 %7, 5
  %154 = icmp ugt i64 %153, %1
  br i1 %154, label %419, label %155

155:                                              ; preds = %152
  %156 = getelementptr inbounds i8, ptr %0, i64 %10
  %157 = load i8, ptr %156, align 1
  %158 = zext i8 %157 to i64
  %159 = shl nuw nsw i64 %158, 24
  %160 = getelementptr inbounds i8, ptr %156, i64 1
  %161 = load i8, ptr %160, align 1
  %162 = zext i8 %161 to i64
  %163 = shl nuw nsw i64 %162, 16
  %164 = or disjoint i64 %163, %159
  %165 = getelementptr inbounds i8, ptr %156, i64 2
  %166 = load i8, ptr %165, align 1
  %167 = zext i8 %166 to i64
  %168 = shl nuw nsw i64 %167, 8
  %169 = or disjoint i64 %164, %168
  %170 = getelementptr inbounds i8, ptr %156, i64 3
  %171 = load i8, ptr %170, align 1
  %172 = zext i8 %171 to i64
  %173 = or disjoint i64 %169, %172
  store i64 %153, ptr %2, align 8
  %174 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %175 = getelementptr inbounds %serde_UpSerdeJNode, ptr %174, i64 0, i32 2
  store i64 %173, ptr %175, align 8
  br label %419

176:                                              ; preds = %86
  %177 = add i64 %7, 9
  %178 = icmp ugt i64 %177, %1
  br i1 %178, label %419, label %179

179:                                              ; preds = %176
  %180 = getelementptr inbounds i8, ptr %0, i64 %10
  %181 = tail call fastcc i64 @up_serde_int_rd_be64(ptr noundef nonnull %180)
  store i64 %177, ptr %2, align 8
  %182 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %183 = getelementptr inbounds %serde_UpSerdeJNode, ptr %182, i64 0, i32 2
  store i64 %181, ptr %183, align 8
  br label %419

184:                                              ; preds = %86
  %185 = add i64 %7, 2
  %186 = icmp ugt i64 %185, %1
  br i1 %186, label %419, label %187

187:                                              ; preds = %184
  store i64 %185, ptr %2, align 8
  %188 = getelementptr inbounds i8, ptr %0, i64 %10
  %189 = load i8, ptr %188, align 1
  %190 = sext i8 %189 to i64
  %191 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %192 = getelementptr inbounds %serde_UpSerdeJNode, ptr %191, i64 0, i32 2
  store i64 %190, ptr %192, align 8
  br label %419

193:                                              ; preds = %86
  %194 = add i64 %7, 3
  %195 = icmp ugt i64 %194, %1
  br i1 %195, label %419, label %196

196:                                              ; preds = %193
  %197 = getelementptr inbounds i8, ptr %0, i64 %10
  %198 = load i8, ptr %197, align 1
  %199 = zext i8 %198 to i16
  %200 = shl nuw i16 %199, 8
  %201 = getelementptr inbounds i8, ptr %197, i64 1
  %202 = load i8, ptr %201, align 1
  %203 = zext i8 %202 to i16
  %204 = or disjoint i16 %200, %203
  store i64 %194, ptr %2, align 8
  %205 = sext i16 %204 to i64
  %206 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %207 = getelementptr inbounds %serde_UpSerdeJNode, ptr %206, i64 0, i32 2
  store i64 %205, ptr %207, align 8
  br label %419

208:                                              ; preds = %86
  %209 = add i64 %7, 5
  %210 = icmp ugt i64 %209, %1
  br i1 %210, label %419, label %211

211:                                              ; preds = %208
  %212 = getelementptr inbounds i8, ptr %0, i64 %10
  %213 = load i8, ptr %212, align 1
  %214 = zext i8 %213 to i32
  %215 = shl nuw i32 %214, 24
  %216 = getelementptr inbounds i8, ptr %212, i64 1
  %217 = load i8, ptr %216, align 1
  %218 = zext i8 %217 to i32
  %219 = shl nuw nsw i32 %218, 16
  %220 = or disjoint i32 %219, %215
  %221 = getelementptr inbounds i8, ptr %212, i64 2
  %222 = load i8, ptr %221, align 1
  %223 = zext i8 %222 to i32
  %224 = shl nuw nsw i32 %223, 8
  %225 = or disjoint i32 %220, %224
  %226 = getelementptr inbounds i8, ptr %212, i64 3
  %227 = load i8, ptr %226, align 1
  %228 = zext i8 %227 to i32
  %229 = or disjoint i32 %225, %228
  store i64 %209, ptr %2, align 8
  %230 = sext i32 %229 to i64
  %231 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %232 = getelementptr inbounds %serde_UpSerdeJNode, ptr %231, i64 0, i32 2
  store i64 %230, ptr %232, align 8
  br label %419

233:                                              ; preds = %86
  %234 = add i64 %7, 9
  %235 = icmp ugt i64 %234, %1
  br i1 %235, label %419, label %236

236:                                              ; preds = %233
  %237 = getelementptr inbounds i8, ptr %0, i64 %10
  %238 = tail call fastcc i64 @up_serde_int_rd_be64(ptr noundef nonnull %237)
  store i64 %234, ptr %2, align 8
  %239 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %240 = getelementptr inbounds %serde_UpSerdeJNode, ptr %239, i64 0, i32 2
  store i64 %238, ptr %240, align 8
  br label %419

241:                                              ; preds = %86, %86
  %242 = add i64 %7, 2
  %243 = icmp ugt i64 %242, %1
  br i1 %243, label %419, label %244

244:                                              ; preds = %241
  store i64 %242, ptr %2, align 8
  %245 = getelementptr inbounds i8, ptr %0, i64 %10
  %246 = load i8, ptr %245, align 1
  %247 = zext i8 %246 to i64
  %248 = add i64 %242, %247
  %249 = icmp ugt i64 %248, %1
  br i1 %249, label %419, label %250

250:                                              ; preds = %244
  %251 = getelementptr inbounds i8, ptr %0, i64 %242
  %252 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef %251, i64 noundef %247)
  %253 = load i64, ptr %2, align 8
  %254 = add i64 %253, %247
  store i64 %254, ptr %2, align 8
  br label %419

255:                                              ; preds = %86, %86
  %256 = add i64 %7, 3
  %257 = icmp ugt i64 %256, %1
  br i1 %257, label %419, label %258

258:                                              ; preds = %255
  %259 = getelementptr inbounds i8, ptr %0, i64 %10
  %260 = load i8, ptr %259, align 1
  %261 = zext i8 %260 to i64
  %262 = shl nuw nsw i64 %261, 8
  %263 = getelementptr inbounds i8, ptr %259, i64 1
  %264 = load i8, ptr %263, align 1
  %265 = zext i8 %264 to i64
  %266 = or disjoint i64 %262, %265
  store i64 %256, ptr %2, align 8
  %267 = add i64 %266, %256
  %268 = icmp ugt i64 %267, %1
  br i1 %268, label %419, label %269

269:                                              ; preds = %258
  %270 = getelementptr inbounds i8, ptr %0, i64 %256
  %271 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef %270, i64 noundef %266)
  %272 = load i64, ptr %2, align 8
  %273 = add i64 %272, %266
  store i64 %273, ptr %2, align 8
  br label %419

274:                                              ; preds = %86, %86
  %275 = add i64 %7, 5
  %276 = icmp ugt i64 %275, %1
  br i1 %276, label %419, label %277

277:                                              ; preds = %274
  %278 = getelementptr inbounds i8, ptr %0, i64 %10
  %279 = load i8, ptr %278, align 1
  %280 = zext i8 %279 to i64
  %281 = shl nuw nsw i64 %280, 24
  %282 = getelementptr inbounds i8, ptr %278, i64 1
  %283 = load i8, ptr %282, align 1
  %284 = zext i8 %283 to i64
  %285 = shl nuw nsw i64 %284, 16
  %286 = or disjoint i64 %285, %281
  %287 = getelementptr inbounds i8, ptr %278, i64 2
  %288 = load i8, ptr %287, align 1
  %289 = zext i8 %288 to i64
  %290 = shl nuw nsw i64 %289, 8
  %291 = or disjoint i64 %286, %290
  %292 = getelementptr inbounds i8, ptr %278, i64 3
  %293 = load i8, ptr %292, align 1
  %294 = zext i8 %293 to i64
  %295 = or disjoint i64 %291, %294
  store i64 %275, ptr %2, align 8
  %296 = add i64 %295, %275
  %297 = icmp ugt i64 %296, %1
  br i1 %297, label %419, label %298

298:                                              ; preds = %277
  %299 = getelementptr inbounds i8, ptr %0, i64 %275
  %300 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef %299, i64 noundef %295)
  %301 = load i64, ptr %2, align 8
  %302 = add i64 %301, %295
  store i64 %302, ptr %2, align 8
  br label %419

303:                                              ; preds = %86
  %304 = and i8 %12, -2
  switch i8 %304, label %419 [
    i8 -36, label %305
    i8 -34, label %354
  ]

305:                                              ; preds = %303
  %306 = icmp eq i8 %12, -36
  br i1 %306, label %307, label %316

307:                                              ; preds = %305
  %308 = add i64 %7, 3
  %309 = icmp ugt i64 %308, %1
  br i1 %309, label %419, label %310

310:                                              ; preds = %307
  %311 = getelementptr inbounds i8, ptr %0, i64 %10
  %312 = load i8, ptr %311, align 1
  %313 = zext i8 %312 to i64
  %314 = shl nuw nsw i64 %313, 8
  %315 = getelementptr inbounds i8, ptr %311, i64 1
  br label %335

316:                                              ; preds = %305
  %317 = add i64 %7, 5
  %318 = icmp ugt i64 %317, %1
  br i1 %318, label %419, label %319

319:                                              ; preds = %316
  %320 = getelementptr inbounds i8, ptr %0, i64 %10
  %321 = load i8, ptr %320, align 1
  %322 = zext i8 %321 to i64
  %323 = shl nuw nsw i64 %322, 24
  %324 = getelementptr inbounds i8, ptr %320, i64 1
  %325 = load i8, ptr %324, align 1
  %326 = zext i8 %325 to i64
  %327 = shl nuw nsw i64 %326, 16
  %328 = or disjoint i64 %327, %323
  %329 = getelementptr inbounds i8, ptr %320, i64 2
  %330 = load i8, ptr %329, align 1
  %331 = zext i8 %330 to i64
  %332 = shl nuw nsw i64 %331, 8
  %333 = or disjoint i64 %328, %332
  %334 = getelementptr inbounds i8, ptr %320, i64 3
  br label %335

335:                                              ; preds = %319, %310
  %336 = phi ptr [ %334, %319 ], [ %315, %310 ]
  %337 = phi i64 [ %333, %319 ], [ %314, %310 ]
  %338 = phi i64 [ %317, %319 ], [ %308, %310 ]
  %339 = load i8, ptr %336, align 1
  %340 = zext i8 %339 to i64
  %341 = or disjoint i64 %337, %340
  store i64 %338, ptr %2, align 8
  %342 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  %343 = icmp eq i64 %341, 0
  br i1 %343, label %419, label %344

344:                                              ; preds = %335
  %345 = add nsw i32 %3, 1
  br label %346

346:                                              ; preds = %344, %351
  %347 = phi i64 [ 0, %344 ], [ %352, %351 ]
  %348 = tail call fastcc ptr @up_serde_int_mp_dec_node(ptr noundef %0, i64 noundef %1, ptr noundef nonnull %2, i32 noundef %345)
  %349 = icmp eq ptr %348, null
  br i1 %349, label %350, label %351

350:                                              ; preds = %346
  tail call void @up_json_free_node(ptr noundef %342)
  br label %419

351:                                              ; preds = %346
  tail call void @up_json_arr_append(ptr noundef %342, ptr noundef nonnull %348)
  %352 = add nuw nsw i64 %347, 1
  %353 = icmp eq i64 %352, %341
  br i1 %353, label %419, label %346

354:                                              ; preds = %303
  %355 = icmp eq i8 %12, -34
  br i1 %355, label %356, label %365

356:                                              ; preds = %354
  %357 = add i64 %7, 3
  %358 = icmp ugt i64 %357, %1
  br i1 %358, label %419, label %359

359:                                              ; preds = %356
  %360 = getelementptr inbounds i8, ptr %0, i64 %10
  %361 = load i8, ptr %360, align 1
  %362 = zext i8 %361 to i64
  %363 = shl nuw nsw i64 %362, 8
  %364 = getelementptr inbounds i8, ptr %360, i64 1
  br label %384

365:                                              ; preds = %354
  %366 = add i64 %7, 5
  %367 = icmp ugt i64 %366, %1
  br i1 %367, label %419, label %368

368:                                              ; preds = %365
  %369 = getelementptr inbounds i8, ptr %0, i64 %10
  %370 = load i8, ptr %369, align 1
  %371 = zext i8 %370 to i64
  %372 = shl nuw nsw i64 %371, 24
  %373 = getelementptr inbounds i8, ptr %369, i64 1
  %374 = load i8, ptr %373, align 1
  %375 = zext i8 %374 to i64
  %376 = shl nuw nsw i64 %375, 16
  %377 = or disjoint i64 %376, %372
  %378 = getelementptr inbounds i8, ptr %369, i64 2
  %379 = load i8, ptr %378, align 1
  %380 = zext i8 %379 to i64
  %381 = shl nuw nsw i64 %380, 8
  %382 = or disjoint i64 %377, %381
  %383 = getelementptr inbounds i8, ptr %369, i64 3
  br label %384

384:                                              ; preds = %368, %359
  %385 = phi ptr [ %383, %368 ], [ %364, %359 ]
  %386 = phi i64 [ %382, %368 ], [ %363, %359 ]
  %387 = phi i64 [ %366, %368 ], [ %357, %359 ]
  %388 = load i8, ptr %385, align 1
  %389 = zext i8 %388 to i64
  %390 = or disjoint i64 %386, %389
  store i64 %387, ptr %2, align 8
  %391 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %392 = icmp eq i64 %390, 0
  br i1 %392, label %419, label %393

393:                                              ; preds = %384
  %394 = add nsw i32 %3, 1
  br label %395

395:                                              ; preds = %393, %415
  %396 = phi i64 [ 0, %393 ], [ %417, %415 ]
  %397 = tail call fastcc ptr @up_serde_int_mp_dec_node(ptr noundef %0, i64 noundef %1, ptr noundef nonnull %2, i32 noundef %394)
  %398 = tail call fastcc ptr @up_serde_int_mp_dec_node(ptr noundef %0, i64 noundef %1, ptr noundef nonnull %2, i32 noundef %394)
  %399 = icmp ne ptr %397, null
  %400 = icmp ne ptr %398, null
  %401 = select i1 %399, i1 %400, i1 false
  br i1 %401, label %406, label %402

402:                                              ; preds = %395
  br i1 %399, label %403, label %404

403:                                              ; preds = %402
  tail call void @up_json_free_node(ptr noundef nonnull %397)
  br label %404

404:                                              ; preds = %403, %402
  br i1 %400, label %405, label %414

405:                                              ; preds = %404
  tail call void @up_json_free_node(ptr noundef nonnull %398)
  br label %414

406:                                              ; preds = %395
  %407 = load i8, ptr %397, align 8
  %408 = icmp eq i8 %407, 5
  br i1 %408, label %409, label %415

409:                                              ; preds = %406
  %410 = getelementptr inbounds %serde_UpSerdeJNode, ptr %397, i64 0, i32 4
  %411 = load ptr, ptr %410, align 8
  %412 = icmp eq ptr %411, null
  %413 = select i1 %412, ptr @.serde_str, ptr %411
  br label %415

414:                                              ; preds = %404, %405
  tail call void @up_json_free_node(ptr noundef %391)
  br label %419

415:                                              ; preds = %406, %409
  %416 = phi ptr [ @.serde_str, %406 ], [ %413, %409 ]
  tail call void @up_json_obj_set_node(ptr noundef %391, ptr noundef nonnull %416, ptr noundef nonnull %398)
  tail call void @up_json_free_node(ptr noundef nonnull %397)
  %417 = add nuw nsw i64 %396, 1
  %418 = icmp eq i64 %417, %390
  br i1 %418, label %419, label %395

419:                                              ; preds = %82, %52, %415, %351, %55, %40, %384, %335, %414, %350, %81, %51, %303, %15, %21, %87, %89, %92, %98, %124, %132, %141, %155, %179, %187, %196, %211, %236, %28, %33, %95, %121, %129, %138, %152, %176, %184, %193, %208, %233, %241, %244, %250, %255, %258, %269, %274, %277, %298, %316, %307, %365, %356, %4, %6
  %420 = phi ptr [ null, %6 ], [ null, %4 ], [ %17, %15 ], [ %23, %21 ], [ %88, %87 ], [ %90, %89 ], [ %93, %92 ], [ %119, %98 ], [ %127, %124 ], [ %136, %132 ], [ %150, %141 ], [ %174, %155 ], [ %182, %179 ], [ %191, %187 ], [ %206, %196 ], [ %231, %211 ], [ %239, %236 ], [ %35, %33 ], [ null, %28 ], [ null, %95 ], [ null, %121 ], [ null, %129 ], [ null, %138 ], [ null, %152 ], [ null, %176 ], [ null, %184 ], [ null, %193 ], [ null, %208 ], [ null, %233 ], [ null, %241 ], [ %252, %250 ], [ null, %244 ], [ null, %255 ], [ %271, %269 ], [ null, %258 ], [ null, %274 ], [ %300, %298 ], [ null, %277 ], [ null, %307 ], [ null, %316 ], [ null, %356 ], [ null, %365 ], [ null, %303 ], [ null, %51 ], [ null, %81 ], [ null, %350 ], [ null, %414 ], [ %342, %335 ], [ %391, %384 ], [ %43, %40 ], [ %58, %55 ], [ %342, %351 ], [ %391, %415 ], [ %43, %52 ], [ %58, %82 ]
  ret ptr %420
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_cbor_encode(i64 noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = tail call ptr @up_json_node_of(i64 noundef %0)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  call fastcc void @up_serde_int_cbor_enc_node(ptr noundef nonnull %2, ptr noundef %3)
  %4 = load ptr, ptr %2, align 8
  %5 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc i64 @up_serde_int_bytes_from(ptr noundef %4, i64 noundef %6)
  %8 = load ptr, ptr %2, align 8
  call void @free(ptr noundef %8)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret i64 %7
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_cbor_enc_node(ptr noundef %0, ptr noundef readonly %1) unnamed_addr {
  %_sd_d0 = load i32, ptr @up_g_serde_enc_depth, align 4
  %_sd_ov = icmp sge i32 %_sd_d0, 128
  br i1 %_sd_ov, label %_sd_bail, label %_sd_go

_sd_bail:
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -10)
  ret void

_sd_go:
  %_sd_d1 = add nsw i32 %_sd_d0, 1
  store i32 %_sd_d1, ptr @up_g_serde_enc_depth, align 4
  %3 = icmp eq ptr %1, null
  br i1 %3, label %6, label %4

4:                                                ; preds = %2
  %5 = load i8, ptr %1, align 8
  switch i8 %5, label %69 [
    i8 1, label %6
    i8 2, label %7
    i8 3, label %12
    i8 4, label %19
    i8 5, label %25
    i8 6, label %31
    i8 7, label %46
  ]

6:                                                ; preds = %4, %2
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -10)
  br label %69

7:                                                ; preds = %4
  %8 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 1
  %9 = load i8, ptr %8, align 1
  %10 = icmp eq i8 %9, 0
  %11 = select i1 %10, i8 -12, i8 -11
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %11)
  br label %69

12:                                               ; preds = %4
  %13 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 2
  %14 = load i64, ptr %13, align 8
  %15 = icmp sgt i64 %14, -1
  br i1 %15, label %16, label %17

16:                                               ; preds = %12
  tail call fastcc void @up_serde_int_cbor_hdr(ptr noundef %0, i8 noundef zeroext 0, i64 noundef %14)
  br label %69

17:                                               ; preds = %12
  %18 = xor i64 %14, -1
  tail call fastcc void @up_serde_int_cbor_hdr(ptr noundef %0, i8 noundef zeroext 1, i64 noundef %18)
  br label %69

19:                                               ; preds = %4
  %20 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 3
  %21 = load i64, ptr %20, align 8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -5)
  %22 = lshr i64 %21, 32
  %23 = trunc i64 %22 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %23)
  %24 = trunc i64 %21 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %24)
  br label %69

25:                                               ; preds = %4
  %26 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 4
  %27 = load ptr, ptr %26, align 8
  %28 = icmp eq ptr %27, null
  %29 = select i1 %28, ptr @.serde_str, ptr %27
  %30 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %29)
  tail call fastcc void @up_serde_int_cbor_hdr(ptr noundef %0, i8 noundef zeroext 3, i64 noundef %30)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %29, i64 noundef %30)
  br label %69

31:                                               ; preds = %4
  %32 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 7
  %33 = load i64, ptr %32, align 8
  tail call fastcc void @up_serde_int_cbor_hdr(ptr noundef %0, i8 noundef zeroext 4, i64 noundef %33)
  %34 = load i64, ptr %32, align 8
  %35 = icmp sgt i64 %34, 0
  br i1 %35, label %36, label %69

36:                                               ; preds = %31
  %37 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 6
  br label %38

38:                                               ; preds = %36, %38
  %39 = phi i64 [ 0, %36 ], [ %43, %38 ]
  %40 = load ptr, ptr %37, align 8
  %41 = getelementptr inbounds ptr, ptr %40, i64 %39
  %42 = load ptr, ptr %41, align 8
  tail call fastcc void @up_serde_int_cbor_enc_node(ptr noundef %0, ptr noundef %42)
  %43 = add nuw nsw i64 %39, 1
  %44 = load i64, ptr %32, align 8
  %45 = icmp slt i64 %43, %44
  br i1 %45, label %38, label %69

46:                                               ; preds = %4
  %47 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 7
  %48 = load i64, ptr %47, align 8
  tail call fastcc void @up_serde_int_cbor_hdr(ptr noundef %0, i8 noundef zeroext 5, i64 noundef %48)
  %49 = load i64, ptr %47, align 8
  %50 = icmp sgt i64 %49, 0
  br i1 %50, label %51, label %69

51:                                               ; preds = %46
  %52 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 5
  %53 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 6
  br label %54

54:                                               ; preds = %51, %54
  %55 = phi i64 [ 0, %51 ], [ %66, %54 ]
  %56 = load ptr, ptr %52, align 8
  %57 = getelementptr inbounds ptr, ptr %56, i64 %55
  %58 = load ptr, ptr %57, align 8
  %59 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %58)
  tail call fastcc void @up_serde_int_cbor_hdr(ptr noundef %0, i8 noundef zeroext 3, i64 noundef %59)
  %60 = load ptr, ptr %52, align 8
  %61 = getelementptr inbounds ptr, ptr %60, i64 %55
  %62 = load ptr, ptr %61, align 8
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef %62, i64 noundef %59)
  %63 = load ptr, ptr %53, align 8
  %64 = getelementptr inbounds ptr, ptr %63, i64 %55
  %65 = load ptr, ptr %64, align 8
  tail call fastcc void @up_serde_int_cbor_enc_node(ptr noundef %0, ptr noundef %65)
  %66 = add nuw nsw i64 %55, 1
  %67 = load i64, ptr %47, align 8
  %68 = icmp slt i64 %66, %67
  br i1 %68, label %54, label %69

69:                                               ; preds = %54, %38, %46, %31, %4, %16, %17, %6, %7, %19, %25
  store i32 %_sd_d0, ptr @up_g_serde_enc_depth, align 4
  ret void
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_cbor_decode(i64 noundef %0) unnamed_addr {
  %2 = alloca i64, align 8
  %3 = tail call ptr @up_deref(i64 noundef %0, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %2)
  store i64 0, ptr %2, align 8
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds %serde_UpSerdeBytes, ptr %3, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = call fastcc ptr @up_serde_int_cbor_dec_node(ptr noundef %4, i64 noundef %6, ptr noundef nonnull %2, i32 noundef 0)
  %8 = icmp eq ptr %7, null
  br i1 %8, label %9, label %10

9:                                                ; preds = %1
  call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.28, i32 noundef 0, i32 noundef 0)
  br label %12

10:                                               ; preds = %1
  %11 = call i64 @up_json_wrap(ptr noundef nonnull %7, i8 noundef signext 1)
  br label %12

12:                                               ; preds = %10, %9
  %13 = phi i64 [ %11, %10 ], [ 0, %9 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %2)
  ret i64 %13
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_cbor_dec_node(ptr noundef %0, i64 noundef %1, ptr noundef %2, i32 noundef %3) unnamed_addr {
  %5 = alloca i64, align 8
  %6 = icmp sgt i32 %3, 128
  br i1 %6, label %156, label %7

7:                                                ; preds = %4
  %8 = load i64, ptr %2, align 8
  %9 = icmp ult i64 %8, %1
  br i1 %9, label %10, label %156

10:                                               ; preds = %7
  %11 = add nuw i64 %8, 1
  store i64 %11, ptr %2, align 8
  %12 = getelementptr inbounds i8, ptr %0, i64 %8
  %13 = load i8, ptr %12, align 1
  %14 = lshr i8 %13, 5
  %15 = and i8 %13, 31
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %5)
  store i64 0, ptr %5, align 8
  %16 = icmp ult i8 %13, 32
  br i1 %16, label %17, label %24

17:                                               ; preds = %10
  %18 = call fastcc i32 @up_serde_int_cbor_read_arg(ptr noundef nonnull %0, i64 noundef %1, ptr noundef nonnull %2, i8 noundef zeroext %15, ptr noundef nonnull %5)
  %19 = icmp eq i32 %18, 0
  br i1 %19, label %154, label %20

20:                                               ; preds = %17
  %21 = load i64, ptr %5, align 8
  %22 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %23 = getelementptr inbounds %serde_UpSerdeJNode, ptr %22, i64 0, i32 2
  store i64 %21, ptr %23, align 8
  br label %154

24:                                               ; preds = %10
  %25 = icmp eq i8 %14, 1
  br i1 %25, label %26, label %34

26:                                               ; preds = %24
  %27 = call fastcc i32 @up_serde_int_cbor_read_arg(ptr noundef nonnull %0, i64 noundef %1, ptr noundef nonnull %2, i8 noundef zeroext %15, ptr noundef nonnull %5)
  %28 = icmp eq i32 %27, 0
  br i1 %28, label %154, label %29

29:                                               ; preds = %26
  %30 = load i64, ptr %5, align 8
  %31 = xor i64 %30, -1
  %32 = tail call ptr @up_json_alloc_node(i8 noundef signext 3)
  %33 = getelementptr inbounds %serde_UpSerdeJNode, ptr %32, i64 0, i32 2
  store i64 %31, ptr %33, align 8
  br label %154

34:                                               ; preds = %24
  %35 = and i8 %13, -64
  %36 = icmp eq i8 %35, 64
  br i1 %36, label %37, label %50

37:                                               ; preds = %34
  %38 = call fastcc i32 @up_serde_int_cbor_read_arg(ptr noundef nonnull %0, i64 noundef %1, ptr noundef nonnull %2, i8 noundef zeroext %15, ptr noundef nonnull %5)
  %39 = icmp eq i32 %38, 0
  br i1 %39, label %154, label %40

40:                                               ; preds = %37
  %41 = load i64, ptr %2, align 8
  %42 = load i64, ptr %5, align 8
  %cbor_rem = sub i64 %1, %41
  %cbor_too_big = icmp ugt i64 %42, 268435456
  %cbor_oob = icmp ugt i64 %42, %cbor_rem
  %44 = or i1 %cbor_too_big, %cbor_oob
  br i1 %44, label %154, label %45

45:                                               ; preds = %40
  %46 = getelementptr inbounds i8, ptr %0, i64 %41
  %47 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef %46, i64 noundef %42)
  %48 = load i64, ptr %2, align 8
  %49 = add i64 %48, %42
  store i64 %49, ptr %2, align 8
  br label %154

50:                                               ; preds = %34
  switch i8 %14, label %107 [
    i8 4, label %51
    i8 5, label %68
    i8 6, label %101
  ]

51:                                               ; preds = %50
  %52 = call fastcc i32 @up_serde_int_cbor_read_arg(ptr noundef nonnull %0, i64 noundef %1, ptr noundef nonnull %2, i8 noundef zeroext %15, ptr noundef nonnull %5)
  %53 = icmp eq i32 %52, 0
  br i1 %53, label %154, label %54

54:                                               ; preds = %51
  %55 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  %56 = load i64, ptr %5, align 8
  %57 = icmp eq i64 %56, 0
  br i1 %57, label %154, label %58

58:                                               ; preds = %54
  %59 = add nsw i32 %3, 1
  br label %60

60:                                               ; preds = %58, %65
  %61 = phi i64 [ 0, %58 ], [ %66, %65 ]
  %62 = tail call fastcc ptr @up_serde_int_cbor_dec_node(ptr noundef %0, i64 noundef %1, ptr noundef nonnull %2, i32 noundef %59)
  %63 = icmp eq ptr %62, null
  br i1 %63, label %64, label %65

64:                                               ; preds = %60
  tail call void @up_json_free_node(ptr noundef %55)
  br label %154

65:                                               ; preds = %60
  tail call void @up_json_arr_append(ptr noundef %55, ptr noundef nonnull %62)
  %66 = add nuw i64 %61, 1
  %67 = icmp eq i64 %66, %56
  br i1 %67, label %154, label %60

68:                                               ; preds = %50
  %69 = call fastcc i32 @up_serde_int_cbor_read_arg(ptr noundef nonnull %0, i64 noundef %1, ptr noundef nonnull %2, i8 noundef zeroext %15, ptr noundef nonnull %5)
  %70 = icmp eq i32 %69, 0
  br i1 %70, label %154, label %71

71:                                               ; preds = %68
  %72 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %73 = load i64, ptr %5, align 8
  %74 = icmp eq i64 %73, 0
  br i1 %74, label %154, label %75

75:                                               ; preds = %71
  %76 = add nsw i32 %3, 1
  br label %77

77:                                               ; preds = %75, %97
  %78 = phi i64 [ 0, %75 ], [ %99, %97 ]
  %79 = tail call fastcc ptr @up_serde_int_cbor_dec_node(ptr noundef %0, i64 noundef %1, ptr noundef nonnull %2, i32 noundef %76)
  %80 = tail call fastcc ptr @up_serde_int_cbor_dec_node(ptr noundef %0, i64 noundef %1, ptr noundef nonnull %2, i32 noundef %76)
  %81 = icmp ne ptr %79, null
  %82 = icmp ne ptr %80, null
  %83 = select i1 %81, i1 %82, i1 false
  br i1 %83, label %88, label %84

84:                                               ; preds = %77
  br i1 %81, label %85, label %86

85:                                               ; preds = %84
  tail call void @up_json_free_node(ptr noundef nonnull %79)
  br label %86

86:                                               ; preds = %85, %84
  br i1 %82, label %87, label %96

87:                                               ; preds = %86
  tail call void @up_json_free_node(ptr noundef nonnull %80)
  br label %96

88:                                               ; preds = %77
  %89 = load i8, ptr %79, align 8
  %90 = icmp eq i8 %89, 5
  br i1 %90, label %91, label %97

91:                                               ; preds = %88
  %92 = getelementptr inbounds %serde_UpSerdeJNode, ptr %79, i64 0, i32 4
  %93 = load ptr, ptr %92, align 8
  %94 = icmp eq ptr %93, null
  %95 = select i1 %94, ptr @.serde_str, ptr %93
  br label %97

96:                                               ; preds = %86, %87
  tail call void @up_json_free_node(ptr noundef %72)
  br label %154

97:                                               ; preds = %88, %91
  %98 = phi ptr [ @.serde_str, %88 ], [ %95, %91 ]
  tail call void @up_json_obj_set_node(ptr noundef %72, ptr noundef nonnull %98, ptr noundef nonnull %80)
  tail call void @up_json_free_node(ptr noundef nonnull %79)
  %99 = add nuw i64 %78, 1
  %100 = icmp eq i64 %99, %73
  br i1 %100, label %154, label %77

101:                                              ; preds = %50
  %102 = call fastcc i32 @up_serde_int_cbor_read_arg(ptr noundef nonnull %0, i64 noundef %1, ptr noundef nonnull %2, i8 noundef zeroext %15, ptr noundef nonnull %5)
  %103 = icmp eq i32 %102, 0
  br i1 %103, label %154, label %104

104:                                              ; preds = %101
  %105 = add nsw i32 %3, 1
  %106 = tail call fastcc ptr @up_serde_int_cbor_dec_node(ptr noundef nonnull %0, i64 noundef %1, ptr noundef nonnull %2, i32 noundef %105)
  br label %154

107:                                              ; preds = %50
  switch i8 %15, label %114 [
    i8 20, label %108
    i8 21, label %111
  ]

108:                                              ; preds = %107
  %109 = tail call ptr @up_json_alloc_node(i8 noundef signext 2)
  %110 = getelementptr inbounds %serde_UpSerdeJNode, ptr %109, i64 0, i32 1
  store i8 0, ptr %110, align 1
  br label %154

111:                                              ; preds = %107
  %112 = tail call ptr @up_json_alloc_node(i8 noundef signext 2)
  %113 = getelementptr inbounds %serde_UpSerdeJNode, ptr %112, i64 0, i32 1
  store i8 1, ptr %113, align 1
  br label %154

114:                                              ; preds = %107
  %115 = and i8 %13, 30
  %116 = icmp eq i8 %115, 22
  br i1 %116, label %117, label %119

117:                                              ; preds = %114
  %118 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %154

119:                                              ; preds = %114
  switch i8 %15, label %154 [
    i8 26, label %120
    i8 27, label %146
  ]

120:                                              ; preds = %119
  %121 = add i64 %8, 5
  %122 = icmp ugt i64 %121, %1
  br i1 %122, label %154, label %123

123:                                              ; preds = %120
  %124 = getelementptr inbounds i8, ptr %0, i64 %11
  %125 = load i8, ptr %124, align 1
  %126 = zext i8 %125 to i32
  %127 = shl nuw i32 %126, 24
  %128 = getelementptr inbounds i8, ptr %124, i64 1
  %129 = load i8, ptr %128, align 1
  %130 = zext i8 %129 to i32
  %131 = shl nuw nsw i32 %130, 16
  %132 = or disjoint i32 %131, %127
  %133 = getelementptr inbounds i8, ptr %124, i64 2
  %134 = load i8, ptr %133, align 1
  %135 = zext i8 %134 to i32
  %136 = shl nuw nsw i32 %135, 8
  %137 = or disjoint i32 %132, %136
  %138 = getelementptr inbounds i8, ptr %124, i64 3
  %139 = load i8, ptr %138, align 1
  %140 = zext i8 %139 to i32
  %141 = or disjoint i32 %137, %140
  store i64 %121, ptr %2, align 8
  %142 = bitcast i32 %141 to float
  %143 = fpext float %142 to double
  %144 = tail call ptr @up_json_alloc_node(i8 noundef signext 4)
  %145 = getelementptr inbounds %serde_UpSerdeJNode, ptr %144, i64 0, i32 3
  store double %143, ptr %145, align 8
  br label %154

146:                                              ; preds = %119
  %147 = add i64 %8, 9
  %148 = icmp ugt i64 %147, %1
  br i1 %148, label %154, label %149

149:                                              ; preds = %146
  %150 = getelementptr inbounds i8, ptr %0, i64 %11
  %151 = tail call fastcc i64 @up_serde_int_rd_be64(ptr noundef nonnull %150)
  store i64 %147, ptr %2, align 8
  %152 = tail call ptr @up_json_alloc_node(i8 noundef signext 4)
  %153 = getelementptr inbounds %serde_UpSerdeJNode, ptr %152, i64 0, i32 3
  store i64 %151, ptr %153, align 8
  br label %154

154:                                              ; preds = %97, %65, %71, %54, %96, %64, %119, %146, %120, %101, %68, %51, %40, %37, %26, %17, %149, %123, %117, %111, %108, %104, %45, %29, %20
  %155 = phi ptr [ %22, %20 ], [ %32, %29 ], [ %47, %45 ], [ %106, %104 ], [ %109, %108 ], [ %112, %111 ], [ %118, %117 ], [ %144, %123 ], [ %152, %149 ], [ null, %17 ], [ null, %26 ], [ null, %37 ], [ null, %40 ], [ null, %51 ], [ null, %68 ], [ null, %101 ], [ null, %120 ], [ null, %146 ], [ null, %119 ], [ null, %64 ], [ null, %96 ], [ %55, %54 ], [ %72, %71 ], [ %55, %65 ], [ %72, %97 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %5)
  br label %156

156:                                              ; preds = %4, %7, %154
  %157 = phi ptr [ %155, %154 ], [ null, %7 ], [ null, %4 ]
  ret ptr %157
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_xlsx_read(i64 noundef %0) unnamed_addr {
  %2 = tail call fastcc ptr @up_serde_int_xlsx_read_all(i64 noundef %0)
  %3 = tail call i64 @up_json_wrap(ptr noundef %2, i8 noundef signext 1)
  ret i64 %3
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_xlsx_read_all(i64 noundef %0) unnamed_addr {
  %2 = alloca ptr, align 8
  %3 = alloca %serde_UpSerdeSB, align 8
  %4 = alloca ptr, align 8
  %5 = alloca %serde_UpSerdeSB, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca [256 x i8], align 16
  %9 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  %10 = tail call fastcc i32 @up_serde_int_zip_has_entry(i64 noundef %0, ptr noundef nonnull @.serde_str.70)
  %11 = icmp eq i32 %10, 0
  br i1 %11, label %44, label %12

12:                                               ; preds = %1
  %13 = tail call fastcc ptr @up_serde_int_zip_extract_str(i64 noundef %0, ptr noundef nonnull @.serde_str.70)
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %4)
  store ptr %13, ptr %4, align 8
  %14 = call fastcc ptr @up_serde_int_xml_parse_elem(ptr noundef nonnull %4, i32 noundef 0)
  %15 = icmp eq ptr %14, null
  br i1 %15, label %43, label %16

16:                                               ; preds = %12
  %17 = tail call ptr @up_json_obj_find(ptr noundef nonnull %14, ptr noundef nonnull @.serde_str.50)
  %18 = icmp eq ptr %17, null
  br i1 %18, label %42, label %19

19:                                               ; preds = %16
  %20 = load i8, ptr %17, align 8
  %21 = icmp eq i8 %20, 6
  br i1 %21, label %22, label %42

22:                                               ; preds = %19
  %23 = getelementptr inbounds %serde_UpSerdeJNode, ptr %17, i64 0, i32 7
  %24 = load i64, ptr %23, align 8
  %25 = icmp sgt i64 %24, 0
  br i1 %25, label %26, label %42

26:                                               ; preds = %22
  %27 = getelementptr inbounds %serde_UpSerdeJNode, ptr %17, i64 0, i32 6
  %28 = getelementptr inbounds %serde_UpSerdeSB, ptr %5, i64 0, i32 1
  br label %29

29:                                               ; preds = %26, %29
  %30 = phi i64 [ 0, %26 ], [ %39, %29 ]
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %5)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %5, i8 0, i64 24, i1 false)
  %31 = load ptr, ptr %27, align 8
  %32 = getelementptr inbounds ptr, ptr %31, i64 %30
  %33 = load ptr, ptr %32, align 8
  call fastcc void @up_serde_int_xml_collect_text(ptr noundef %33, ptr noundef nonnull %5, i32 noundef 0)
  %34 = load ptr, ptr %5, align 8
  %35 = icmp eq ptr %34, null
  %36 = select i1 %35, ptr @.serde_str, ptr %34
  %37 = load i64, ptr %28, align 8
  %38 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %36, i64 noundef %37)
  tail call void @up_json_arr_append(ptr noundef %9, ptr noundef %38)
  tail call void @free(ptr noundef %34)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %5)
  %39 = add nuw nsw i64 %30, 1
  %40 = load i64, ptr %23, align 8
  %41 = icmp slt i64 %39, %40
  br i1 %41, label %29, label %42

42:                                               ; preds = %29, %22, %19, %16
  tail call void @up_json_free_node(ptr noundef nonnull %14)
  br label %43

43:                                               ; preds = %42, %12
  tail call void @free(ptr noundef %13)
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4)
  br label %44

44:                                               ; preds = %43, %1
  %45 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %46 = tail call fastcc i32 @up_serde_int_zip_has_entry(i64 noundef %0, ptr noundef nonnull @.serde_str.71)
  %47 = icmp eq i32 %46, 0
  br i1 %47, label %88, label %48

48:                                               ; preds = %44
  %49 = tail call fastcc ptr @up_serde_int_zip_extract_str(i64 noundef %0, ptr noundef nonnull @.serde_str.71)
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %6)
  store ptr %49, ptr %6, align 8
  %50 = call fastcc ptr @up_serde_int_xml_parse_elem(ptr noundef nonnull %6, i32 noundef 0)
  %51 = icmp eq ptr %50, null
  br i1 %51, label %87, label %52

52:                                               ; preds = %48
  %53 = tail call ptr @up_json_obj_find(ptr noundef nonnull %50, ptr noundef nonnull @.serde_str.50)
  %54 = icmp eq ptr %53, null
  br i1 %54, label %86, label %55

55:                                               ; preds = %52
  %56 = load i8, ptr %53, align 8
  %57 = icmp eq i8 %56, 6
  br i1 %57, label %58, label %86

58:                                               ; preds = %55
  %59 = getelementptr inbounds %serde_UpSerdeJNode, ptr %53, i64 0, i32 7
  %60 = load i64, ptr %59, align 8
  %61 = icmp sgt i64 %60, 0
  br i1 %61, label %62, label %86

62:                                               ; preds = %58
  %63 = getelementptr inbounds %serde_UpSerdeJNode, ptr %53, i64 0, i32 6
  br label %64

64:                                               ; preds = %62, %82
  %65 = phi i64 [ 0, %62 ], [ %83, %82 ]
  %66 = load ptr, ptr %63, align 8
  %67 = getelementptr inbounds ptr, ptr %66, i64 %65
  %68 = load ptr, ptr %67, align 8
  %69 = tail call fastcc ptr @up_serde_int_xml_attr(ptr noundef %68, ptr noundef nonnull @.serde_str.72)
  %70 = load ptr, ptr %63, align 8
  %71 = getelementptr inbounds ptr, ptr %70, i64 %65
  %72 = load ptr, ptr %71, align 8
  %73 = tail call fastcc ptr @up_serde_int_xml_attr(ptr noundef %72, ptr noundef nonnull @.serde_str.73)
  %74 = load i8, ptr %69, align 1
  %75 = icmp eq i8 %74, 0
  br i1 %75, label %82, label %76

76:                                               ; preds = %64
  %77 = load i8, ptr %73, align 1
  %78 = icmp eq i8 %77, 0
  br i1 %78, label %82, label %79

79:                                               ; preds = %76
  %80 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %73)
  %81 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %73, i64 noundef %80)
  tail call void @up_json_obj_set_node(ptr noundef %45, ptr noundef nonnull %69, ptr noundef %81)
  br label %82

82:                                               ; preds = %79, %76, %64
  %83 = add nuw nsw i64 %65, 1
  %84 = load i64, ptr %59, align 8
  %85 = icmp slt i64 %83, %84
  br i1 %85, label %64, label %86

86:                                               ; preds = %82, %58, %55, %52
  tail call void @up_json_free_node(ptr noundef nonnull %50)
  br label %87

87:                                               ; preds = %86, %48
  tail call void @free(ptr noundef %49)
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %6)
  br label %88

88:                                               ; preds = %87, %44
  %89 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %90 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  %91 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %92 = tail call fastcc i32 @up_serde_int_zip_has_entry(i64 noundef %0, ptr noundef nonnull @.serde_str.74)
  %93 = icmp eq i32 %92, 0
  br i1 %93, label %370, label %94

94:                                               ; preds = %88
  %95 = tail call fastcc ptr @up_serde_int_zip_extract_str(i64 noundef %0, ptr noundef nonnull @.serde_str.74)
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %7)
  store ptr %95, ptr %7, align 8
  %96 = call fastcc ptr @up_serde_int_xml_parse_elem(ptr noundef nonnull %7, i32 noundef 0)
  %97 = icmp eq ptr %96, null
  br i1 %97, label %369, label %98

98:                                               ; preds = %94
  %99 = tail call fastcc ptr @up_serde_int_xml_find_child(ptr noundef nonnull %96, ptr noundef nonnull @.serde_str.30)
  %100 = icmp eq ptr %99, null
  br i1 %100, label %368, label %101

101:                                              ; preds = %98
  %102 = tail call ptr @up_json_obj_find(ptr noundef nonnull %99, ptr noundef nonnull @.serde_str.50)
  %103 = icmp eq ptr %102, null
  br i1 %103, label %368, label %104

104:                                              ; preds = %101
  %105 = load i8, ptr %102, align 8
  %106 = icmp eq i8 %105, 6
  br i1 %106, label %107, label %368

107:                                              ; preds = %104
  %108 = getelementptr inbounds %serde_UpSerdeJNode, ptr %102, i64 0, i32 7
  %109 = load i64, ptr %108, align 8
  %110 = icmp sgt i64 %109, 0
  br i1 %110, label %111, label %368

111:                                              ; preds = %107
  %112 = getelementptr inbounds %serde_UpSerdeJNode, ptr %102, i64 0, i32 6
  %113 = getelementptr inbounds %serde_UpSerdeSB, ptr %3, i64 0, i32 1
  %114 = icmp ne ptr %9, null
  %115 = getelementptr inbounds %serde_UpSerdeJNode, ptr %9, i64 0, i32 7
  %116 = getelementptr inbounds %serde_UpSerdeJNode, ptr %9, i64 0, i32 6
  br label %117

117:                                              ; preds = %111, %364
  %118 = phi i64 [ 0, %111 ], [ %365, %364 ]
  %119 = load ptr, ptr %112, align 8
  %120 = getelementptr inbounds ptr, ptr %119, i64 %118
  %121 = load ptr, ptr %120, align 8
  %122 = call fastcc ptr @up_serde_int_xml_attr(ptr noundef %121, ptr noundef nonnull @.serde_str.75)
  %123 = load ptr, ptr %112, align 8
  %124 = getelementptr inbounds ptr, ptr %123, i64 %118
  %125 = load ptr, ptr %124, align 8
  %126 = call fastcc ptr @up_serde_int_xml_attr(ptr noundef %125, ptr noundef nonnull @.serde_str.76)
  %127 = call fastcc ptr @up_serde_int_jstr(ptr noundef nonnull %122)
  call void @up_json_arr_append(ptr noundef %90, ptr noundef %127)
  call void @llvm.lifetime.start.p0(i64 256, ptr nonnull %8)
  %128 = load i8, ptr %126, align 1
  %129 = icmp eq i8 %128, 0
  br i1 %129, label %152, label %130

130:                                              ; preds = %117
  %131 = call ptr @up_json_obj_find(ptr noundef %45, ptr noundef nonnull %126)
  %132 = icmp eq ptr %131, null
  br i1 %132, label %152, label %133

133:                                              ; preds = %130
  %134 = load i8, ptr %131, align 8
  %135 = icmp eq i8 %134, 5
  br i1 %135, label %136, label %152

136:                                              ; preds = %133
  %137 = getelementptr inbounds %serde_UpSerdeJNode, ptr %131, i64 0, i32 4
  %138 = load ptr, ptr %137, align 8
  %139 = icmp eq ptr %138, null
  br i1 %139, label %152, label %140

140:                                              ; preds = %136
  %141 = load i8, ptr %138, align 1
  switch i8 %141, label %145 [
    i8 0, label %152
    i8 47, label %142
  ]

142:                                              ; preds = %140
  %143 = getelementptr inbounds i8, ptr %138, i64 1
  %144 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %8, i64 noundef 256, ptr noundef nonnull @.serde_str.77, ptr noundef nonnull %143)
  br label %155

145:                                              ; preds = %140
  %146 = call i32 @memcmp(ptr noundef nonnull dereferenceable(3) %138, ptr noundef nonnull dereferenceable(3) @.serde_str.78, i64 noundef 3)
  %147 = icmp eq i32 %146, 0
  br i1 %147, label %148, label %150

148:                                              ; preds = %145
  %149 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %8, i64 noundef 256, ptr noundef nonnull @.serde_str.77, ptr noundef nonnull %138)
  br label %155

150:                                              ; preds = %145
  %151 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %8, i64 noundef 256, ptr noundef nonnull @.serde_str.79, ptr noundef nonnull %138)
  br label %155

152:                                              ; preds = %117, %140, %136, %133, %130
  %153 = add nuw nsw i64 %118, 1
  %154 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %8, i64 noundef 256, ptr noundef nonnull @.serde_str.80, i64 noundef %153)
  br label %155

155:                                              ; preds = %142, %150, %148, %152
  %156 = call fastcc i32 @up_serde_int_zip_has_entry(i64 noundef %0, ptr noundef nonnull %8)
  %157 = icmp eq i32 %156, 0
  br i1 %157, label %362, label %158

158:                                              ; preds = %155
  %159 = call fastcc ptr @up_serde_int_zip_extract_str(i64 noundef %0, ptr noundef nonnull %8)
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %2)
  store ptr %159, ptr %2, align 8
  %160 = call fastcc ptr @up_serde_int_xml_parse_elem(ptr noundef nonnull %2, i32 noundef 0)
  %161 = call ptr @up_json_alloc_node(i8 noundef signext 6)
  %162 = icmp eq ptr %160, null
  br i1 %162, label %361, label %163

163:                                              ; preds = %158
  %164 = call fastcc ptr @up_serde_int_xml_find_child(ptr noundef nonnull %160, ptr noundef nonnull @.serde_str.81)
  %165 = icmp eq ptr %164, null
  br i1 %165, label %360, label %166

166:                                              ; preds = %163
  %167 = call ptr @up_json_obj_find(ptr noundef nonnull %164, ptr noundef nonnull @.serde_str.50)
  %168 = icmp eq ptr %167, null
  br i1 %168, label %360, label %169

169:                                              ; preds = %166
  %170 = load i8, ptr %167, align 8
  %171 = icmp eq i8 %170, 6
  br i1 %171, label %172, label %360

172:                                              ; preds = %169
  %173 = getelementptr inbounds %serde_UpSerdeJNode, ptr %167, i64 0, i32 7
  %174 = load i64, ptr %173, align 8
  %175 = icmp sgt i64 %174, 0
  br i1 %175, label %176, label %360

176:                                              ; preds = %172
  %177 = getelementptr inbounds %serde_UpSerdeJNode, ptr %167, i64 0, i32 6
  br label %178

178:                                              ; preds = %356, %176
  %179 = phi i64 [ 0, %176 ], [ %357, %356 ]
  %180 = load ptr, ptr %177, align 8
  %181 = getelementptr inbounds ptr, ptr %180, i64 %179
  %182 = load ptr, ptr %181, align 8
  %183 = call ptr @up_json_alloc_node(i8 noundef signext 6)
  %184 = call ptr @up_json_obj_find(ptr noundef %182, ptr noundef nonnull @.serde_str.50)
  %185 = icmp eq ptr %184, null
  br i1 %185, label %356, label %186

186:                                              ; preds = %178
  %187 = load i8, ptr %184, align 8
  %188 = icmp eq i8 %187, 6
  br i1 %188, label %189, label %356

189:                                              ; preds = %186
  %190 = getelementptr inbounds %serde_UpSerdeJNode, ptr %184, i64 0, i32 7
  %191 = load i64, ptr %190, align 8
  %192 = icmp sgt i64 %191, 0
  br i1 %192, label %193, label %356

193:                                              ; preds = %189
  %194 = getelementptr inbounds %serde_UpSerdeJNode, ptr %184, i64 0, i32 6
  br label %195

195:                                              ; preds = %350, %193
  %196 = phi i64 [ 0, %193 ], [ %352, %350 ]
  %197 = phi i64 [ 0, %193 ], [ %353, %350 ]
  %198 = load ptr, ptr %194, align 8
  %199 = getelementptr inbounds ptr, ptr %198, i64 %197
  %200 = load ptr, ptr %199, align 8
  %201 = call fastcc ptr @up_serde_int_xml_attr(ptr noundef %200, ptr noundef nonnull @.serde_str.82)
  %202 = load i8, ptr %201, align 1
  %203 = icmp eq i8 %202, 0
  br i1 %203, label %229, label %204

204:                                              ; preds = %195, %211
  %205 = phi i8 [ %221, %211 ], [ %202, %195 ]
  %206 = phi i64 [ %220, %211 ], [ 0, %195 ]
  %207 = phi ptr [ %212, %211 ], [ %201, %195 ]
  %208 = and i8 %205, -33
  %209 = add i8 %208, -65
  %210 = icmp ult i8 %209, 26
  br i1 %210, label %211, label %223

211:                                              ; preds = %204
  %212 = getelementptr inbounds i8, ptr %207, i64 1
  %213 = add nsw i8 %205, -97
  %214 = icmp ult i8 %213, 26
  %215 = add nsw i8 %205, -32
  %216 = select i1 %214, i8 %215, i8 %205
  %col_cap_chk = icmp sgt i64 %206, 16384
  %col_base = select i1 %col_cap_chk, i64 16384, i64 %206
  %217 = mul nsw i64 %col_base, 26
  %218 = zext nneg i8 %216 to i64
  %219 = add i64 %217, -64
  %220 = add i64 %219, %218
  %221 = load i8, ptr %212, align 1
  %222 = icmp eq i8 %221, 0
  br i1 %222, label %223, label %204

223:                                              ; preds = %211, %204
  %224 = phi i64 [ %220, %211 ], [ %206, %204 ]
  %225 = freeze i64 %224
  %226 = icmp sgt i64 %225, 0
  %227 = add nsw i64 %225, -1
  %col_hi = icmp sgt i64 %227, 16383
  %col_clamped = select i1 %col_hi, i64 16383, i64 %227
  %228 = select i1 %226, i64 %col_clamped, i64 0
  br label %229

229:                                              ; preds = %223, %195
  %230 = phi i64 [ %228, %223 ], [ %196, %195 ]
  %231 = icmp slt i64 %196, %230
  br i1 %231, label %232, label %237

232:                                              ; preds = %229, %232
  %233 = phi i64 [ %235, %232 ], [ %196, %229 ]
  %234 = call ptr @up_json_alloc_node(i8 noundef signext 1)
  call void @up_json_arr_append(ptr noundef %183, ptr noundef %234)
  %235 = add i64 %233, 1
  %236 = icmp eq i64 %235, %230
  br i1 %236, label %237, label %232

237:                                              ; preds = %232, %229
  %238 = phi i64 [ %196, %229 ], [ %230, %232 ]
  %239 = call fastcc ptr @up_serde_int_xml_attr(ptr noundef %200, ptr noundef nonnull @.serde_str.83)
  %240 = call fastcc ptr @up_serde_int_xml_find_child(ptr noundef %200, ptr noundef nonnull @.serde_str.84)
  %241 = call fastcc ptr @up_serde_int_xml_find_child(ptr noundef %200, ptr noundef nonnull @.serde_str.85)
  %242 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %239, ptr noundef nonnull dereferenceable(2) @.serde_str.86)
  %243 = icmp eq i32 %242, 0
  %244 = icmp ne ptr %240, null
  %245 = select i1 %243, i1 %244, i1 false
  br i1 %245, label %246, label %270

246:                                              ; preds = %237
  %247 = call ptr @up_json_obj_find(ptr noundef nonnull %240, ptr noundef nonnull @.serde_str.49)
  %248 = icmp eq ptr %247, null
  br i1 %248, label %268, label %249

249:                                              ; preds = %246
  %250 = load i8, ptr %247, align 8
  %251 = icmp eq i8 %250, 5
  br i1 %251, label %252, label %268

252:                                              ; preds = %249
  %253 = getelementptr inbounds %serde_UpSerdeJNode, ptr %247, i64 0, i32 4
  %254 = load ptr, ptr %253, align 8
  %255 = icmp eq ptr %254, null
  br i1 %255, label %268, label %256

256:                                              ; preds = %252
  %257 = call i64 @strtoll(ptr nocapture noundef nonnull %254, ptr noundef null, i32 noundef 10)
  %258 = icmp sgt i64 %257, -1
  %259 = select i1 %114, i1 %258, i1 false
  br i1 %259, label %260, label %268

260:                                              ; preds = %256
  %261 = load i64, ptr %115, align 8
  %262 = icmp slt i64 %257, %261
  br i1 %262, label %263, label %268

263:                                              ; preds = %260
  %264 = load ptr, ptr %116, align 8
  %265 = getelementptr inbounds ptr, ptr %264, i64 %257
  %266 = load ptr, ptr %265, align 8
  %267 = call ptr @up_json_clone_node(ptr noundef %266)
  br label %345

268:                                              ; preds = %260, %256, %252, %249, %246
  %269 = call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull @.serde_str, i64 noundef 0)
  br label %345

270:                                              ; preds = %237
  %271 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %239, ptr noundef nonnull dereferenceable(10) @.serde_str.87)
  %272 = icmp eq i32 %271, 0
  %273 = icmp ne ptr %241, null
  %274 = select i1 %272, i1 %273, i1 false
  br i1 %274, label %275, label %281

275:                                              ; preds = %270
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  call fastcc void @up_serde_int_xml_collect_text(ptr noundef nonnull %241, ptr noundef nonnull %3, i32 noundef 0)
  %276 = load ptr, ptr %3, align 8
  %277 = icmp eq ptr %276, null
  %278 = select i1 %277, ptr @.serde_str, ptr %276
  %279 = load i64, ptr %113, align 8
  %280 = call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %278, i64 noundef %279)
  call void @free(ptr noundef %276)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  br label %345

281:                                              ; preds = %270
  %282 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %239, ptr noundef nonnull dereferenceable(2) @.serde_str.88)
  %283 = icmp eq i32 %282, 0
  %284 = select i1 %283, i1 %244, i1 false
  br i1 %284, label %285, label %303

285:                                              ; preds = %281
  %286 = call ptr @up_json_obj_find(ptr noundef nonnull %240, ptr noundef nonnull @.serde_str.49)
  %287 = icmp eq ptr %286, null
  br i1 %287, label %298, label %288

288:                                              ; preds = %285
  %289 = load i8, ptr %286, align 8
  %290 = icmp eq i8 %289, 5
  br i1 %290, label %291, label %298

291:                                              ; preds = %288
  %292 = getelementptr inbounds %serde_UpSerdeJNode, ptr %286, i64 0, i32 4
  %293 = load ptr, ptr %292, align 8
  %294 = icmp eq ptr %293, null
  br i1 %294, label %298, label %295

295:                                              ; preds = %291
  %296 = load i8, ptr %293, align 1
  %297 = icmp eq i8 %296, 49
  br label %298

298:                                              ; preds = %295, %291, %288, %285
  %299 = phi i1 [ false, %291 ], [ false, %288 ], [ false, %285 ], [ %297, %295 ]
  %300 = call ptr @up_json_alloc_node(i8 noundef signext 2)
  %301 = zext i1 %299 to i8
  %302 = getelementptr inbounds %serde_UpSerdeJNode, ptr %300, i64 0, i32 1
  store i8 %301, ptr %302, align 1
  br label %350

303:                                              ; preds = %281
  %304 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %239, ptr noundef nonnull dereferenceable(4) @.serde_str.89)
  %305 = icmp eq i32 %304, 0
  br i1 %305, label %310, label %306

306:                                              ; preds = %303
  %307 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %239, ptr noundef nonnull dereferenceable(2) @.serde_str.90)
  %308 = icmp eq i32 %307, 0
  %309 = select i1 %308, i1 %244, i1 false
  br i1 %309, label %311, label %326

310:                                              ; preds = %303
  br i1 %244, label %311, label %348

311:                                              ; preds = %310, %306
  %312 = call ptr @up_json_obj_find(ptr noundef nonnull %240, ptr noundef nonnull @.serde_str.49)
  %313 = icmp eq ptr %312, null
  br i1 %313, label %322, label %314

314:                                              ; preds = %311
  %315 = load i8, ptr %312, align 8
  %316 = icmp eq i8 %315, 5
  br i1 %316, label %317, label %322

317:                                              ; preds = %314
  %318 = getelementptr inbounds %serde_UpSerdeJNode, ptr %312, i64 0, i32 4
  %319 = load ptr, ptr %318, align 8
  %320 = icmp eq ptr %319, null
  %321 = select i1 %320, ptr @.serde_str, ptr %319
  br label %322

322:                                              ; preds = %317, %314, %311
  %323 = phi ptr [ @.serde_str, %314 ], [ @.serde_str, %311 ], [ %321, %317 ]
  %324 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %323)
  %325 = call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %323, i64 noundef %324)
  br label %345

326:                                              ; preds = %306
  br i1 %244, label %327, label %348

327:                                              ; preds = %326
  %328 = call ptr @up_json_obj_find(ptr noundef nonnull %240, ptr noundef nonnull @.serde_str.49)
  %329 = icmp eq ptr %328, null
  br i1 %329, label %338, label %330

330:                                              ; preds = %327
  %331 = load i8, ptr %328, align 8
  %332 = icmp eq i8 %331, 5
  br i1 %332, label %333, label %338

333:                                              ; preds = %330
  %334 = getelementptr inbounds %serde_UpSerdeJNode, ptr %328, i64 0, i32 4
  %335 = load ptr, ptr %334, align 8
  %336 = icmp eq ptr %335, null
  %337 = select i1 %336, ptr @.serde_str, ptr %335
  br label %338

338:                                              ; preds = %333, %330, %327
  %339 = phi ptr [ @.serde_str, %330 ], [ @.serde_str, %327 ], [ %337, %333 ]
  %340 = load i8, ptr %339, align 1
  %341 = icmp eq i8 %340, 0
  br i1 %341, label %348, label %342

342:                                              ; preds = %338
  %343 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %339)
  %344 = call fastcc ptr @up_serde_int_infer_scalar(ptr noundef nonnull %339, i64 noundef %343)
  br label %345

345:                                              ; preds = %342, %322, %275, %268, %263
  %346 = phi ptr [ %280, %275 ], [ %325, %322 ], [ %267, %263 ], [ %269, %268 ], [ %344, %342 ]
  %347 = icmp eq ptr %346, null
  br i1 %347, label %348, label %350

348:                                              ; preds = %345, %338, %326, %310
  %349 = call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %350

350:                                              ; preds = %348, %345, %298
  %351 = phi ptr [ %349, %348 ], [ %346, %345 ], [ %300, %298 ]
  call void @up_json_arr_append(ptr noundef %183, ptr noundef %351)
  %352 = add nsw i64 %238, 1
  %353 = add nuw nsw i64 %197, 1
  %354 = load i64, ptr %190, align 8
  %355 = icmp slt i64 %353, %354
  br i1 %355, label %195, label %356

356:                                              ; preds = %350, %189, %186, %178
  call void @up_json_arr_append(ptr noundef %161, ptr noundef %183)
  %357 = add nuw nsw i64 %179, 1
  %358 = load i64, ptr %173, align 8
  %359 = icmp slt i64 %357, %358
  br i1 %359, label %178, label %360

360:                                              ; preds = %356, %172, %169, %166, %163
  call void @up_json_free_node(ptr noundef nonnull %160)
  br label %361

361:                                              ; preds = %158, %360
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %2)
  call void @up_json_obj_set_node(ptr noundef %91, ptr noundef nonnull %122, ptr noundef %161)
  call void @free(ptr noundef %159)
  br label %364

362:                                              ; preds = %155
  %363 = call ptr @up_json_alloc_node(i8 noundef signext 6)
  call void @up_json_obj_set_node(ptr noundef %91, ptr noundef nonnull %122, ptr noundef %363)
  br label %364

364:                                              ; preds = %362, %361
  call void @llvm.lifetime.end.p0(i64 256, ptr nonnull %8)
  %365 = add nuw nsw i64 %118, 1
  %366 = load i64, ptr %108, align 8
  %367 = icmp slt i64 %365, %366
  br i1 %367, label %117, label %368

368:                                              ; preds = %364, %107, %101, %104, %98
  call void @up_json_free_node(ptr noundef nonnull %96)
  br label %369

369:                                              ; preds = %368, %94
  call void @free(ptr noundef %95)
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %7)
  br label %370

370:                                              ; preds = %369, %88
  call void @up_json_obj_set_node(ptr noundef %89, ptr noundef nonnull @.serde_str.30, ptr noundef %90)
  call void @up_json_obj_set_node(ptr noundef %89, ptr noundef nonnull @.serde_str.29, ptr noundef %91)
  call void @up_json_free_node(ptr noundef %9)
  call void @up_json_free_node(ptr noundef %45)
  ret ptr %89
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_xlsx_read_sheet(i64 noundef %0, ptr noundef %1) unnamed_addr {
  %3 = tail call fastcc ptr @up_serde_int_xlsx_read_all(i64 noundef %0)
  %4 = tail call ptr @up_json_obj_find(ptr noundef %3, ptr noundef nonnull @.serde_str.29)
  %5 = icmp ne ptr %4, null
  %6 = icmp ne ptr %1, null
  %7 = and i1 %6, %5
  br i1 %7, label %8, label %13

8:                                                ; preds = %2
  %9 = tail call ptr @up_json_obj_find(ptr noundef nonnull %4, ptr noundef nonnull %1)
  %10 = icmp eq ptr %9, null
  br i1 %10, label %13, label %11

11:                                               ; preds = %8
  %12 = tail call ptr @up_json_clone_node(ptr noundef nonnull %9)
  br label %15

13:                                               ; preds = %2, %8
  %14 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  br label %15

15:                                               ; preds = %13, %11
  %16 = phi ptr [ %12, %11 ], [ %14, %13 ]
  tail call void @up_json_free_node(ptr noundef %3)
  %17 = tail call i64 @up_json_wrap(ptr noundef %16, i8 noundef signext 1)
  ret i64 %17
}

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal i64 @up_serde_xlsx_sheet_names(i64 noundef %0) unnamed_addr {
  %2 = tail call fastcc ptr @up_serde_int_xlsx_read_all(i64 noundef %0)
  %3 = tail call ptr @up_json_obj_find(ptr noundef %2, ptr noundef nonnull @.serde_str.30)
  %4 = tail call i32 @up_scope_current()
  %5 = tail call i64 @up_list_new(i32 noundef %4, i64 noundef 0, i64 noundef 8, i8 noundef signext 2, i32 noundef 0, i32 noundef 0)
  %6 = icmp eq ptr %3, null
  br i1 %6, label %36, label %7

7:                                                ; preds = %1
  %8 = load i8, ptr %3, align 8
  %9 = icmp eq i8 %8, 6
  br i1 %9, label %10, label %36

10:                                               ; preds = %7
  %11 = getelementptr inbounds %serde_UpSerdeJNode, ptr %3, i64 0, i32 7
  %12 = load i64, ptr %11, align 8
  %13 = icmp sgt i64 %12, 0
  br i1 %13, label %14, label %36

14:                                               ; preds = %10
  %15 = getelementptr inbounds %serde_UpSerdeJNode, ptr %3, i64 0, i32 6
  br label %16

16:                                               ; preds = %14, %28
  %17 = phi i64 [ 0, %14 ], [ %33, %28 ]
  %18 = load ptr, ptr %15, align 8
  %19 = getelementptr inbounds ptr, ptr %18, i64 %17
  %20 = load ptr, ptr %19, align 8
  %21 = load i8, ptr %20, align 8
  %22 = icmp eq i8 %21, 5
  br i1 %22, label %23, label %28

23:                                               ; preds = %16
  %24 = getelementptr inbounds %serde_UpSerdeJNode, ptr %20, i64 0, i32 4
  %25 = load ptr, ptr %24, align 8
  %26 = icmp eq ptr %25, null
  %27 = select i1 %26, ptr @.serde_str, ptr %25
  br label %28

28:                                               ; preds = %23, %16
  %29 = phi ptr [ @.serde_str, %16 ], [ %27, %23 ]
  %30 = tail call ptr @up_list_push_slot(i64 noundef %5, i32 noundef 0, i32 noundef 0)
  %31 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %29)
  %32 = tail call ptr @up_str_copy_scope(ptr noundef nonnull %29, i64 noundef %31)
  store ptr %32, ptr %30, align 8
  %33 = add nuw nsw i64 %17, 1
  %34 = load i64, ptr %11, align 8
  %35 = icmp slt i64 %33, %34
  br i1 %35, label %16, label %36

36:                                               ; preds = %28, %10, %7, %1
  tail call void @up_json_free_node(ptr noundef %2)
  ret i64 %5
}

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal i64 @up_serde_xlsx_write(i64 noundef %0) unnamed_addr {
  %2 = tail call ptr @up_json_node_of(i64 noundef %0)
  %3 = icmp eq ptr %2, null
  br i1 %3, label %7, label %4

4:                                                ; preds = %1
  %5 = load i8, ptr %2, align 8
  %6 = icmp eq i8 %5, 7
  br i1 %6, label %8, label %7

7:                                                ; preds = %4, %1
  tail call void @up_throw_code_msg(i64 noundef 400, ptr noundef nonnull @.serde_str.31, i32 noundef 0, i32 noundef 0)
  br label %24

8:                                                ; preds = %4
  %9 = tail call ptr @up_json_obj_find(ptr noundef nonnull %2, ptr noundef nonnull @.serde_str.29)
  %10 = tail call ptr @up_json_obj_find(ptr noundef nonnull %2, ptr noundef nonnull @.serde_str.30)
  %11 = icmp eq ptr %9, null
  br i1 %11, label %22, label %12

12:                                               ; preds = %8
  %13 = load i8, ptr %9, align 8
  %14 = icmp eq i8 %13, 7
  %15 = icmp ne ptr %10, null
  %16 = select i1 %14, i1 %15, i1 false
  br i1 %16, label %17, label %22

17:                                               ; preds = %12
  %18 = load i8, ptr %10, align 8
  %19 = icmp eq i8 %18, 6
  br i1 %19, label %20, label %22

20:                                               ; preds = %17
  %21 = tail call fastcc i64 @up_serde_int_xlsx_write_obj(ptr noundef nonnull %9)
  br label %24

22:                                               ; preds = %17, %12, %8
  %23 = tail call fastcc i64 @up_serde_int_xlsx_write_obj(ptr noundef nonnull %2)
  br label %24

24:                                               ; preds = %20, %22, %7
  %25 = phi i64 [ 0, %7 ], [ %21, %20 ], [ %23, %22 ]
  ret i64 %25
}

; Function Attrs: nounwind optsize
define internal fastcc i64 @up_serde_int_xlsx_write_obj(ptr noundef readonly %0) unnamed_addr {
  %2 = alloca [16 x i8], align 16
  %3 = alloca %serde_UpSerdeSB, align 8
  %4 = alloca [160 x i8], align 16
  %5 = alloca %serde_UpSerdeSB, align 8
  %6 = alloca %serde_UpSerdeSB, align 8
  %7 = alloca [256 x i8], align 16
  %8 = alloca %serde_UpSerdeSB, align 8
  %9 = alloca [64 x i8], align 16
  %10 = alloca [16 x i8], align 16
  %11 = alloca [64 x i8], align 16
  %12 = alloca [64 x i8], align 16
  %13 = alloca [160 x i8], align 16
  %14 = tail call i32 @up_scope_current()
  %15 = tail call i64 @up_list_new(i32 noundef %14, i64 noundef 0, i64 noundef 8, i8 noundef signext 2, i32 noundef 0, i32 noundef 0)
  %16 = tail call i64 @up_list_new(i32 noundef %14, i64 noundef 0, i64 noundef 8, i8 noundef signext 1, i32 noundef 0, i32 noundef 0)
  %17 = icmp eq ptr %0, null
  br i1 %17, label %24, label %18

18:                                               ; preds = %1
  %19 = load i8, ptr %0, align 8
  %20 = icmp eq i8 %19, 7
  br i1 %20, label %21, label %24

21:                                               ; preds = %18
  %22 = getelementptr inbounds %serde_UpSerdeJNode, ptr %0, i64 0, i32 7
  %23 = load i64, ptr %22, align 8
  br label %24

24:                                               ; preds = %1, %18, %21
  %25 = phi i64 [ %23, %21 ], [ 0, %18 ], [ 0, %1 ]
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %3, i8 0, i64 24, i1 false)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %3, ptr noundef nonnull @.serde_str.91, i64 noundef 535)
  %26 = icmp sgt i64 %25, 0
  br i1 %26, label %32, label %27

27:                                               ; preds = %32, %24
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %3, ptr noundef nonnull @.serde_str.93, i64 noundef 8)
  %28 = load ptr, ptr %3, align 8
  tail call fastcc void @up_serde_int_xlsx_add_zip(i64 noundef %15, i64 noundef %16, ptr noundef nonnull @.serde_str.94, ptr noundef %28)
  tail call void @free(ptr noundef %28)
  tail call fastcc void @up_serde_int_xlsx_add_zip(i64 noundef %15, i64 noundef %16, ptr noundef nonnull @.serde_str.95, ptr noundef nonnull @.serde_str.96)
  tail call fastcc void @up_serde_int_xlsx_add_zip(i64 noundef %15, i64 noundef %16, ptr noundef nonnull @.serde_str.97, ptr noundef nonnull @.serde_str.98)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %5)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %5, i8 0, i64 24, i1 false)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %6)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %6, i8 0, i64 24, i1 false)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %5, ptr noundef nonnull @.serde_str.99, i64 noundef 217)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %6, ptr noundef nonnull @.serde_str.100, i64 noundef 139)
  br i1 %26, label %29, label %38

29:                                               ; preds = %27
  %30 = getelementptr inbounds %serde_UpSerdeJNode, ptr %0, i64 0, i32 5
  %31 = getelementptr inbounds %serde_UpSerdeJNode, ptr %0, i64 0, i32 6
  br label %45

32:                                               ; preds = %24, %32
  %33 = phi i64 [ %34, %32 ], [ 0, %24 ]
  call void @llvm.lifetime.start.p0(i64 160, ptr nonnull %4)
  %34 = add nuw nsw i64 %33, 1
  %35 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %4, i64 noundef 160, ptr noundef nonnull @.serde_str.92, i64 noundef %34)
  %36 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %4)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %3, ptr noundef nonnull %4, i64 noundef %36)
  call void @llvm.lifetime.end.p0(i64 160, ptr nonnull %4)
  %37 = icmp eq i64 %34, %25
  br i1 %37, label %27, label %32

38:                                               ; preds = %160, %27
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %5, ptr noundef nonnull @.serde_str.113, i64 noundef 20)
  call void @llvm.lifetime.start.p0(i64 160, ptr nonnull %13)
  %39 = add nsw i64 %25, 1
  %40 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %13, i64 noundef 160, ptr noundef nonnull @.serde_str.114, i64 noundef %39)
  %41 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %13)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %6, ptr noundef nonnull %13, i64 noundef %41)
  %42 = load ptr, ptr %5, align 8
  call fastcc void @up_serde_int_xlsx_add_zip(i64 noundef %15, i64 noundef %16, ptr noundef nonnull @.serde_str.74, ptr noundef %42)
  %43 = load ptr, ptr %6, align 8
  call fastcc void @up_serde_int_xlsx_add_zip(i64 noundef %15, i64 noundef %16, ptr noundef nonnull @.serde_str.71, ptr noundef %43)
  call void @free(ptr noundef %42)
  call void @free(ptr noundef %43)
  %44 = call i64 @up_comp_zip_pack(i64 noundef %15, i64 noundef %16, i64 noundef 6)
  call void @llvm.lifetime.end.p0(i64 160, ptr nonnull %13)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %6)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %5)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  ret i64 %44

45:                                               ; preds = %29, %160
  %46 = phi i64 [ 0, %29 ], [ %50, %160 ]
  call void @llvm.lifetime.start.p0(i64 256, ptr nonnull %7)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %5, ptr noundef nonnull @.serde_str.101, i64 noundef 13)
  %47 = load ptr, ptr %30, align 8
  %48 = getelementptr inbounds ptr, ptr %47, i64 %46
  %49 = load ptr, ptr %48, align 8
  call fastcc void @up_serde_int_xml_esc(ptr noundef nonnull %5, ptr noundef %49)
  %50 = add nuw nsw i64 %46, 1
  %51 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %7, i64 noundef 256, ptr noundef nonnull @.serde_str.102, i64 noundef %50, i64 noundef %50)
  %52 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %7)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %5, ptr noundef nonnull %7, i64 noundef %52)
  %53 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %7, i64 noundef 256, ptr noundef nonnull @.serde_str.103, i64 noundef %50, i64 noundef %50)
  %54 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %7)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %6, ptr noundef nonnull %7, i64 noundef %54)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %8)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %8, i8 0, i64 24, i1 false)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %8, ptr noundef nonnull @.serde_str.104, i64 noundef 143)
  %55 = load ptr, ptr %31, align 8
  %56 = getelementptr inbounds ptr, ptr %55, i64 %46
  %57 = load ptr, ptr %56, align 8
  %58 = icmp eq ptr %57, null
  br i1 %58, label %160, label %59

59:                                               ; preds = %45
  %60 = load i8, ptr %57, align 8
  %61 = icmp eq i8 %60, 6
  br i1 %61, label %62, label %160

62:                                               ; preds = %59
  %63 = getelementptr inbounds %serde_UpSerdeJNode, ptr %57, i64 0, i32 7
  %64 = load i64, ptr %63, align 8
  %65 = icmp sgt i64 %64, 0
  br i1 %65, label %66, label %160

66:                                               ; preds = %62
  %67 = getelementptr inbounds %serde_UpSerdeJNode, ptr %57, i64 0, i32 6
  br label %68

68:                                               ; preds = %66, %157
  %69 = phi i64 [ 0, %66 ], [ %70, %157 ]
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull %9)
  %70 = add nuw nsw i64 %69, 1
  %71 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %9, i64 noundef 64, ptr noundef nonnull @.serde_str.105, i64 noundef %70)
  %72 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %9)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %8, ptr noundef nonnull %9, i64 noundef %72)
  %73 = load ptr, ptr %67, align 8
  %74 = getelementptr inbounds ptr, ptr %73, i64 %69
  %75 = load ptr, ptr %74, align 8
  %76 = icmp eq ptr %75, null
  br i1 %76, label %157, label %77

77:                                               ; preds = %68
  %78 = load i8, ptr %75, align 8
  %79 = icmp eq i8 %78, 6
  br i1 %79, label %80, label %157

80:                                               ; preds = %77
  %81 = getelementptr inbounds %serde_UpSerdeJNode, ptr %75, i64 0, i32 7
  %82 = load i64, ptr %81, align 8
  %83 = icmp sgt i64 %82, 0
  br i1 %83, label %84, label %157

84:                                               ; preds = %80
  %85 = getelementptr inbounds %serde_UpSerdeJNode, ptr %75, i64 0, i32 6
  br label %86

86:                                               ; preds = %84, %153
  %87 = phi i64 [ %82, %84 ], [ %154, %153 ]
  %88 = phi i64 [ 0, %84 ], [ %155, %153 ]
  %89 = load ptr, ptr %85, align 8
  %90 = getelementptr inbounds ptr, ptr %89, i64 %88
  %91 = load ptr, ptr %90, align 8
  %92 = icmp eq ptr %91, null
  br i1 %92, label %153, label %93

93:                                               ; preds = %86
  %94 = load i8, ptr %91, align 8
  %95 = icmp eq i8 %94, 1
  br i1 %95, label %153, label %96

96:                                               ; preds = %93
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %10)
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull %11)
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %2)
  %97 = add nuw nsw i64 %88, 1
  br label %104

98:                                               ; preds = %104
  %99 = and i64 %111, 4294967295
  %100 = icmp eq i64 %99, 0
  br i1 %100, label %124, label %101

101:                                              ; preds = %98
  %102 = shl i64 %111, 32
  %103 = ashr exact i64 %102, 32
  br label %115

104:                                              ; preds = %104, %96
  %105 = phi i64 [ 0, %96 ], [ %111, %104 ]
  %106 = phi i64 [ %97, %96 ], [ %113, %104 ]
  %107 = add nsw i64 %106, -1
  %108 = urem i64 %107, 26
  %109 = trunc i64 %108 to i8
  %110 = add nuw nsw i8 %109, 65
  %111 = add nuw i64 %105, 1
  %112 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 %105
  store i8 %110, ptr %112, align 1
  %113 = udiv i64 %107, 26
  %114 = icmp ult i64 %107, 26
  br i1 %114, label %98, label %104

115:                                              ; preds = %115, %101
  %116 = phi i64 [ 0, %101 ], [ %122, %115 ]
  %117 = xor i64 %116, -1
  %118 = add nsw i64 %103, %117
  %119 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 %118
  %120 = load i8, ptr %119, align 1
  %121 = getelementptr inbounds i8, ptr %10, i64 %116
  store i8 %120, ptr %121, align 1
  %122 = add nuw nsw i64 %116, 1
  %123 = icmp eq i64 %122, %99
  br i1 %123, label %124, label %115

124:                                              ; preds = %115, %98
  %125 = getelementptr inbounds i8, ptr %10, i64 %99
  store i8 0, ptr %125, align 1
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %2)
  %126 = load i8, ptr %91, align 8
  switch i8 %126, label %151 [
    i8 3, label %127
    i8 4, label %132
    i8 2, label %137
    i8 5, label %144
  ]

127:                                              ; preds = %124
  %128 = getelementptr inbounds %serde_UpSerdeJNode, ptr %91, i64 0, i32 2
  %129 = load i64, ptr %128, align 8
  %130 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %11, i64 noundef 64, ptr noundef nonnull @.serde_str.106, ptr noundef nonnull %10, i64 noundef %70, i64 noundef %129)
  %131 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %11)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %8, ptr noundef nonnull %11, i64 noundef %131)
  br label %151

132:                                              ; preds = %124
  %133 = getelementptr inbounds %serde_UpSerdeJNode, ptr %91, i64 0, i32 3
  %134 = load double, ptr %133, align 8
  %135 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %11, i64 noundef 64, ptr noundef nonnull @.serde_str.107, ptr noundef nonnull %10, i64 noundef %70, double noundef %134)
  %136 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %11)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %8, ptr noundef nonnull %11, i64 noundef %136)
  br label %151

137:                                              ; preds = %124
  %138 = getelementptr inbounds %serde_UpSerdeJNode, ptr %91, i64 0, i32 1
  %139 = load i8, ptr %138, align 1
  %140 = icmp ne i8 %139, 0
  %141 = zext i1 %140 to i32
  %142 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %11, i64 noundef 64, ptr noundef nonnull @.serde_str.108, ptr noundef nonnull %10, i64 noundef %70, i32 noundef %141)
  %143 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %11)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %8, ptr noundef nonnull %11, i64 noundef %143)
  br label %151

144:                                              ; preds = %124
  %145 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %11, i64 noundef 64, ptr noundef nonnull @.serde_str.109, ptr noundef nonnull %10, i64 noundef %70)
  %146 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %11)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %8, ptr noundef nonnull %11, i64 noundef %146)
  %147 = getelementptr inbounds %serde_UpSerdeJNode, ptr %91, i64 0, i32 4
  %148 = load ptr, ptr %147, align 8
  %149 = icmp eq ptr %148, null
  %150 = select i1 %149, ptr @.serde_str, ptr %148
  call fastcc void @up_serde_int_xml_esc(ptr noundef nonnull %8, ptr noundef nonnull %150)
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %8, ptr noundef nonnull @.serde_str.110, i64 noundef 13)
  br label %151

151:                                              ; preds = %124, %132, %144, %137, %127
  call void @llvm.lifetime.end.p0(i64 64, ptr nonnull %11)
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %10)
  %152 = load i64, ptr %81, align 8
  br label %153

153:                                              ; preds = %86, %93, %151
  %154 = phi i64 [ %87, %86 ], [ %87, %93 ], [ %152, %151 ]
  %155 = add nuw nsw i64 %88, 1
  %156 = icmp slt i64 %155, %154
  br i1 %156, label %86, label %157

157:                                              ; preds = %153, %80, %77, %68
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %8, ptr noundef nonnull @.serde_str.111, i64 noundef 6)
  call void @llvm.lifetime.end.p0(i64 64, ptr nonnull %9)
  %158 = load i64, ptr %63, align 8
  %159 = icmp slt i64 %70, %158
  br i1 %159, label %68, label %160

160:                                              ; preds = %157, %62, %59, %45
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %8, ptr noundef nonnull @.serde_str.112, i64 noundef 24)
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull %12)
  %161 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %12, i64 noundef 64, ptr noundef nonnull @.serde_str.80, i64 noundef %50)
  %162 = load ptr, ptr %8, align 8
  call fastcc void @up_serde_int_xlsx_add_zip(i64 noundef %15, i64 noundef %16, ptr noundef nonnull %12, ptr noundef %162)
  call void @free(ptr noundef %162)
  call void @llvm.lifetime.end.p0(i64 64, ptr nonnull %12)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %8)
  call void @llvm.lifetime.end.p0(i64 256, ptr nonnull %7)
  %163 = icmp eq i64 %50, %25
  br i1 %163, label %38, label %45
}

; Function Attrs: nounwind optsize
define internal i64 @up_serde_xlsx_write_sheet(ptr noundef %0, i64 noundef %1) unnamed_addr {
  %3 = tail call ptr @up_json_node_of(i64 noundef %1)
  %4 = tail call ptr @up_json_alloc_node(i8 noundef signext 7)
  %5 = icmp eq ptr %0, null
  br i1 %5, label %10, label %6

6:                                                ; preds = %2
  %7 = load i8, ptr %0, align 1
  %8 = icmp eq i8 %7, 0
  %9 = select i1 %8, ptr @.serde_str.32, ptr %0
  br label %10

10:                                               ; preds = %6, %2
  %11 = phi ptr [ @.serde_str.32, %2 ], [ %9, %6 ]
  %12 = icmp eq ptr %3, null
  br i1 %12, label %15, label %13

13:                                               ; preds = %10
  %14 = tail call ptr @up_json_clone_node(ptr noundef nonnull %3)
  br label %17

15:                                               ; preds = %10
  %16 = tail call ptr @up_json_alloc_node(i8 noundef signext 6)
  br label %17

17:                                               ; preds = %15, %13
  %18 = phi ptr [ %14, %13 ], [ %16, %15 ]
  tail call void @up_json_obj_set_node(ptr noundef %4, ptr noundef %11, ptr noundef %18)
  %19 = tail call fastcc i64 @up_serde_int_xlsx_write_obj(ptr noundef %4)
  tail call void @up_json_free_node(ptr noundef %4)
  ret i64 %19
}

; Function Attrs: nounwind optsize
define internal fastcc noundef i32 @up_serde_int_sb_res(ptr nocapture noundef %0, i64 noundef %1) unnamed_addr {
  %cap_add_bad = icmp ugt i64 %1, 268435456
  br i1 %cap_add_bad, label %sb_oom_ret, label %sb_ok_add
sb_oom_ret:
  ret i32 0
sb_ok_add:
  %3 = getelementptr inbounds %serde_UpSerdeSB, ptr %0, i64 0, i32 1
  %4 = load i64, ptr %3, align 8
  %5 = add i64 %1, 1
  %6 = add i64 %5, %4
  %cap_tot_bad = icmp ugt i64 %6, 268435456
  br i1 %cap_tot_bad, label %sb_oom_ret, label %sb_chk_cap
sb_chk_cap:
  %7 = getelementptr inbounds %serde_UpSerdeSB, ptr %0, i64 0, i32 2
  %8 = load i64, ptr %7, align 8
  %9 = icmp ugt i64 %6, %8
  br i1 %9, label %10, label %23

10:                                               ; preds = %sb_chk_cap
  %11 = icmp eq i64 %8, 0
  %12 = shl i64 %8, 1
  %13 = select i1 %11, i64 128, i64 %12
  br label %14

14:                                               ; preds = %14, %10
  %15 = phi i64 [ %13, %10 ], [ %17, %14 ]
  %16 = icmp ult i64 %15, %6
  %17 = shl i64 %15, 1
  br i1 %16, label %14, label %18

18:                                               ; preds = %14
  %19 = load ptr, ptr %0, align 8
  %20 = tail call ptr @realloc(ptr noundef %19, i64 noundef %15)
  %21 = icmp eq ptr %20, null
  br i1 %21, label %23, label %22

22:                                               ; preds = %18
  store ptr %20, ptr %0, align 8
  store i64 %15, ptr %7, align 8
  br label %23

23:                                               ; preds = %22, %18, %sb_chk_cap
  %24 = phi i32 [ 1, %sb_chk_cap ], [ 1, %22 ], [ 0, %18 ]
  ret i32 %24
}

; Function Attrs: optsize

; Function Attrs: mustprogress nocallback nofree nounwind willreturn memory(argmem: readwrite)

; Function Attrs: mustprogress nofree nounwind optsize willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite)

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_sb_mem(ptr nocapture noundef %0, ptr nocapture noundef readonly %1, i64 noundef %2) unnamed_addr {
  %4 = icmp eq i64 %2, 0
  br i1 %4, label %17, label %5

5:                                                ; preds = %3
  %6 = tail call fastcc i32 @up_serde_int_sb_res(ptr noundef %0, i64 noundef %2)
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %17, label %8

8:                                                ; preds = %5
  %9 = load ptr, ptr %0, align 8
  %10 = getelementptr inbounds %serde_UpSerdeSB, ptr %0, i64 0, i32 1
  %11 = load i64, ptr %10, align 8
  %12 = getelementptr inbounds i8, ptr %9, i64 %11
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %12, ptr align 1 %1, i64 %2, i1 false)
  %13 = load i64, ptr %10, align 8
  %14 = add i64 %13, %2
  store i64 %14, ptr %10, align 8
  %15 = load ptr, ptr %0, align 8
  %16 = getelementptr inbounds i8, ptr %15, i64 %14
  store i8 0, ptr %16, align 1
  br label %17

17:                                               ; preds = %8, %5, %3
  ret void
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_jstr(ptr noundef %0) unnamed_addr {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %5, label %3

3:                                                ; preds = %1
  %4 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0)
  br label %5

5:                                                ; preds = %1, %3
  %6 = phi ptr [ @.serde_str, %1 ], [ %0, %3 ]
  %7 = phi i64 [ 0, %1 ], [ %4, %3 ]
  %8 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %6, i64 noundef %7)
  ret ptr %8
}

; Function Attrs: mustprogress nofree nounwind optsize willreturn

; Function Attrs: mustprogress nofree nounwind optsize willreturn

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_xml_esc(ptr nocapture noundef %0, ptr noundef readonly %1) unnamed_addr {
  %3 = icmp eq ptr %1, null
  br i1 %3, label %14, label %4

4:                                                ; preds = %2, %12
  %5 = phi ptr [ %13, %12 ], [ %1, %2 ]
  %6 = load i8, ptr %5, align 1
  switch i8 %6, label %11 [
    i8 0, label %14
    i8 38, label %7
    i8 60, label %8
    i8 62, label %9
    i8 34, label %10
  ]

7:                                                ; preds = %4
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.13, i64 noundef 5)
  br label %12

8:                                                ; preds = %4
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.14, i64 noundef 4)
  br label %12

9:                                                ; preds = %4
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.15, i64 noundef 4)
  br label %12

10:                                               ; preds = %4
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.16, i64 noundef 6)
  br label %12

11:                                               ; preds = %4
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %6)
  br label %12

12:                                               ; preds = %7, %9, %11, %10, %8
  %13 = getelementptr inbounds i8, ptr %5, i64 1
  br label %4

14:                                               ; preds = %4, %2
  ret void
}

; Function Attrs: nounwind optsize
define internal fastcc noalias noundef ptr @up_serde_int_toml_parse_str(ptr nocapture noundef %0) unnamed_addr {
  %2 = alloca %serde_UpSerdeSB, align 8
  %3 = load ptr, ptr %0, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %2)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %2, i8 0, i64 24, i1 false)
  %4 = load i8, ptr %3, align 1
  switch i8 %4, label %226 [
    i8 34, label %5
    i8 39, label %62
  ]

5:                                                ; preds = %1
  %6 = getelementptr inbounds i8, ptr %3, i64 1
  %7 = load i8, ptr %6, align 1
  %8 = icmp eq i8 %7, 34
  br i1 %8, label %9, label %13

9:                                                ; preds = %5
  %10 = getelementptr inbounds i8, ptr %3, i64 2
  %11 = load i8, ptr %10, align 1
  %12 = icmp eq i8 %11, 34
  br i1 %12, label %14, label %13

13:                                               ; preds = %5, %9
  br label %96

14:                                               ; preds = %9
  %15 = getelementptr inbounds i8, ptr %3, i64 3
  %16 = load i8, ptr %15, align 1
  %17 = icmp eq i8 %16, 13
  %18 = getelementptr inbounds i8, ptr %3, i64 4
  %19 = select i1 %17, ptr %18, ptr %15
  %20 = load i8, ptr %19, align 1
  %21 = icmp eq i8 %20, 10
  %22 = zext i1 %21 to i64
  %23 = getelementptr inbounds i8, ptr %19, i64 %22
  br label %24

24:                                               ; preds = %58, %14
  %25 = phi ptr [ %23, %14 ], [ %59, %58 ]
  %26 = load i8, ptr %25, align 1
  br label %27

27:                                               ; preds = %44, %24
  %28 = phi i8 [ %26, %24 ], [ %45, %44 ]
  %29 = phi ptr [ %25, %24 ], [ %46, %44 ]
  switch i8 %28, label %56 [
    i8 0, label %226
    i8 34, label %30
    i8 92, label %38
  ]

30:                                               ; preds = %27
  %31 = getelementptr inbounds i8, ptr %29, i64 1
  %32 = load i8, ptr %31, align 1
  %33 = icmp eq i8 %32, 34
  br i1 %33, label %34, label %56

34:                                               ; preds = %30
  %35 = getelementptr inbounds i8, ptr %29, i64 2
  %36 = load i8, ptr %35, align 1
  %37 = icmp eq i8 %36, 34
  br i1 %37, label %60, label %56

38:                                               ; preds = %27
  %39 = getelementptr inbounds i8, ptr %29, i64 1
  %40 = load i8, ptr %39, align 1
  switch i8 %40, label %50 [
    i8 0, label %56
    i8 110, label %51
    i8 114, label %52
    i8 116, label %53
    i8 92, label %42
    i8 34, label %43
    i8 10, label %41
    i8 13, label %41
  ]

41:                                               ; preds = %38, %38
  br label %44

42:                                               ; preds = %38
  br label %53

43:                                               ; preds = %38
  br label %53

44:                                               ; preds = %41, %47
  %45 = phi i8 [ %49, %47 ], [ %40, %41 ]
  %46 = phi ptr [ %48, %47 ], [ %39, %41 ]
  switch i8 %45, label %27 [
    i8 13, label %47
    i8 10, label %47
    i8 32, label %47
    i8 9, label %47
  ]

47:                                               ; preds = %44, %44, %44, %44
  %48 = getelementptr inbounds i8, ptr %46, i64 1
  %49 = load i8, ptr %48, align 1
  br label %44

50:                                               ; preds = %38
  br label %53

51:                                               ; preds = %38
  br label %53

52:                                               ; preds = %38
  br label %53

53:                                               ; preds = %38, %52, %51, %42, %50, %43
  %54 = phi i8 [ %40, %42 ], [ %40, %50 ], [ %40, %43 ], [ 10, %51 ], [ 13, %52 ], [ 9, %38 ]
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %54)
  %55 = getelementptr inbounds i8, ptr %29, i64 2
  br label %58

56:                                               ; preds = %27, %38, %34, %30
  %57 = getelementptr inbounds i8, ptr %29, i64 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %28)
  br label %58

58:                                               ; preds = %56, %53
  %59 = phi ptr [ %55, %53 ], [ %57, %56 ]
  br label %24

60:                                               ; preds = %34
  %61 = getelementptr inbounds i8, ptr %29, i64 3
  br label %226

62:                                               ; preds = %1
  %63 = getelementptr inbounds i8, ptr %3, i64 1
  %64 = load i8, ptr %63, align 1
  %65 = icmp eq i8 %64, 39
  br i1 %65, label %66, label %70

66:                                               ; preds = %62
  %67 = getelementptr inbounds i8, ptr %3, i64 2
  %68 = load i8, ptr %67, align 1
  %69 = icmp eq i8 %68, 39
  br i1 %69, label %71, label %70

70:                                               ; preds = %62, %66
  br label %217

71:                                               ; preds = %66
  %72 = getelementptr inbounds i8, ptr %3, i64 3
  %73 = load i8, ptr %72, align 1
  %74 = icmp eq i8 %73, 13
  %75 = getelementptr inbounds i8, ptr %3, i64 4
  %76 = select i1 %74, ptr %75, ptr %72
  %77 = load i8, ptr %76, align 1
  %78 = icmp eq i8 %77, 10
  %79 = zext i1 %78 to i64
  %80 = getelementptr inbounds i8, ptr %76, i64 %79
  br label %81

81:                                               ; preds = %92, %71
  %82 = phi ptr [ %80, %71 ], [ %93, %92 ]
  %83 = load i8, ptr %82, align 1
  switch i8 %83, label %92 [
    i8 0, label %226
    i8 39, label %84
  ]

84:                                               ; preds = %81
  %85 = getelementptr inbounds i8, ptr %82, i64 1
  %86 = load i8, ptr %85, align 1
  %87 = icmp eq i8 %86, 39
  br i1 %87, label %88, label %92

88:                                               ; preds = %84
  %89 = getelementptr inbounds i8, ptr %82, i64 2
  %90 = load i8, ptr %89, align 1
  %91 = icmp eq i8 %90, 39
  br i1 %91, label %94, label %92

92:                                               ; preds = %84, %81, %88
  %93 = getelementptr inbounds i8, ptr %82, i64 1
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %83)
  br label %81

94:                                               ; preds = %88
  %95 = getelementptr inbounds i8, ptr %82, i64 3
  br label %226

96:                                               ; preds = %104, %13
  %97 = phi ptr [ %3, %13 ], [ %105, %104 ]
  %98 = getelementptr inbounds i8, ptr %97, i64 1
  %99 = load i8, ptr %98, align 1
  switch i8 %99, label %212 [
    i8 0, label %213
    i8 34, label %213
    i8 10, label %213
    i8 92, label %100
  ]

100:                                              ; preds = %96
  %101 = getelementptr inbounds i8, ptr %97, i64 2
  %102 = load i8, ptr %101, align 1
  switch i8 %102, label %211 [
    i8 0, label %212
    i8 110, label %103
    i8 114, label %106
    i8 116, label %107
    i8 98, label %108
    i8 102, label %109
    i8 92, label %110
    i8 34, label %111
    i8 117, label %112
  ]

103:                                              ; preds = %100
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 10)
  br label %104

104:                                              ; preds = %103, %107, %109, %111, %211, %110, %108, %106, %204, %195, %212
  %105 = phi ptr [ %98, %212 ], [ %101, %103 ], [ %101, %106 ], [ %101, %107 ], [ %101, %108 ], [ %101, %109 ], [ %101, %110 ], [ %101, %111 ], [ %101, %211 ], [ %125, %204 ], [ %101, %195 ]
  br label %96

106:                                              ; preds = %100
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 13)
  br label %104

107:                                              ; preds = %100
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 9)
  br label %104

108:                                              ; preds = %100
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 8)
  br label %104

109:                                              ; preds = %100
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 12)
  br label %104

110:                                              ; preds = %100
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 92)
  br label %104

111:                                              ; preds = %100
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext 34)
  br label %104

112:                                              ; preds = %100
  %113 = getelementptr inbounds i8, ptr %97, i64 3
  %114 = load i8, ptr %113, align 1
  %115 = icmp eq i8 %114, 0
  br i1 %115, label %211, label %116

116:                                              ; preds = %112
  %117 = getelementptr inbounds i8, ptr %97, i64 4
  %118 = load i8, ptr %117, align 1
  %119 = icmp eq i8 %118, 0
  br i1 %119, label %211, label %120

120:                                              ; preds = %116
  %121 = getelementptr inbounds i8, ptr %97, i64 5
  %122 = load i8, ptr %121, align 1
  %123 = icmp eq i8 %122, 0
  br i1 %123, label %211, label %124

124:                                              ; preds = %120
  %125 = getelementptr inbounds i8, ptr %97, i64 6
  %126 = load i8, ptr %125, align 1
  %127 = icmp eq i8 %126, 0
  br i1 %127, label %211, label %128

128:                                              ; preds = %124
  %129 = sext i8 %114 to i32
  %130 = add i8 %114, -48
  %131 = icmp ult i8 %130, 10
  br i1 %131, label %132, label %134

132:                                              ; preds = %128
  %133 = add nsw i32 %129, -48
  br label %144

134:                                              ; preds = %128
  %135 = add i8 %114, -97
  %136 = icmp ult i8 %135, 6
  br i1 %136, label %137, label %139

137:                                              ; preds = %134
  %138 = add nsw i32 %129, -87
  br label %144

139:                                              ; preds = %134
  %140 = add i8 %114, -65
  %141 = icmp ult i8 %140, 6
  %142 = add nsw i32 %129, -55
  %143 = select i1 %141, i32 %142, i32 -1
  br label %144

144:                                              ; preds = %132, %137, %139
  %145 = phi i32 [ %133, %132 ], [ %138, %137 ], [ %143, %139 ]
  %146 = sext i8 %118 to i32
  %147 = add i8 %118, -48
  %148 = icmp ult i8 %147, 10
  br i1 %148, label %149, label %151

149:                                              ; preds = %144
  %150 = add nsw i32 %146, -48
  br label %161

151:                                              ; preds = %144
  %152 = add i8 %118, -97
  %153 = icmp ult i8 %152, 6
  br i1 %153, label %154, label %156

154:                                              ; preds = %151
  %155 = add nsw i32 %146, -87
  br label %161

156:                                              ; preds = %151
  %157 = add i8 %118, -65
  %158 = icmp ult i8 %157, 6
  %159 = add nsw i32 %146, -55
  %160 = select i1 %158, i32 %159, i32 -1
  br label %161

161:                                              ; preds = %149, %154, %156
  %162 = phi i32 [ %150, %149 ], [ %155, %154 ], [ %160, %156 ]
  %163 = sext i8 %122 to i32
  %164 = add i8 %122, -48
  %165 = icmp ult i8 %164, 10
  br i1 %165, label %166, label %168

166:                                              ; preds = %161
  %167 = add nsw i32 %163, -48
  br label %178

168:                                              ; preds = %161
  %169 = add i8 %122, -97
  %170 = icmp ult i8 %169, 6
  br i1 %170, label %171, label %173

171:                                              ; preds = %168
  %172 = add nsw i32 %163, -87
  br label %178

173:                                              ; preds = %168
  %174 = add i8 %122, -65
  %175 = icmp ult i8 %174, 6
  %176 = add nsw i32 %163, -55
  %177 = select i1 %175, i32 %176, i32 -1
  br label %178

178:                                              ; preds = %166, %171, %173
  %179 = phi i32 [ %167, %166 ], [ %172, %171 ], [ %177, %173 ]
  %180 = sext i8 %126 to i32
  %181 = add i8 %126, -48
  %182 = icmp ult i8 %181, 10
  br i1 %182, label %183, label %185

183:                                              ; preds = %178
  %184 = add nsw i32 %180, -48
  br label %195

185:                                              ; preds = %178
  %186 = add i8 %126, -97
  %187 = icmp ult i8 %186, 6
  br i1 %187, label %188, label %190

188:                                              ; preds = %185
  %189 = add nsw i32 %180, -87
  br label %195

190:                                              ; preds = %185
  %191 = add i8 %126, -65
  %192 = icmp ult i8 %191, 6
  %193 = add nsw i32 %180, -55
  %194 = select i1 %192, i32 %193, i32 -1
  br label %195

195:                                              ; preds = %183, %188, %190
  %196 = phi i32 [ %184, %183 ], [ %189, %188 ], [ %194, %190 ]
  %197 = icmp sgt i32 %145, -1
  %198 = icmp sgt i32 %162, -1
  %199 = select i1 %197, i1 %198, i1 false
  %200 = icmp sgt i32 %179, -1
  %201 = select i1 %199, i1 %200, i1 false
  %202 = icmp sgt i32 %196, -1
  %203 = select i1 %201, i1 %202, i1 false
  br i1 %203, label %204, label %104

204:                                              ; preds = %195
  %205 = shl nuw nsw i32 %145, 12
  %206 = shl nuw nsw i32 %162, 8
  %207 = or i32 %206, %205
  %208 = shl nuw nsw i32 %179, 4
  %209 = or i32 %207, %208
  %210 = or i32 %209, %196
  call fastcc void @up_serde_int_utf8_push(ptr noundef nonnull %2, i32 noundef %210)
  br label %104

211:                                              ; preds = %100, %124, %120, %116, %112
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %102)
  br label %104

212:                                              ; preds = %100, %96
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %99)
  br label %104

213:                                              ; preds = %96, %96, %96
  %214 = icmp eq i8 %99, 34
  %215 = getelementptr inbounds i8, ptr %97, i64 2
  %216 = select i1 %214, ptr %215, ptr %98
  br label %226

217:                                              ; preds = %70, %221
  %218 = phi ptr [ %219, %221 ], [ %3, %70 ]
  %219 = getelementptr inbounds i8, ptr %218, i64 1
  %220 = load i8, ptr %219, align 1
  switch i8 %220, label %221 [
    i8 0, label %222
    i8 39, label %222
    i8 10, label %222
  ]

221:                                              ; preds = %217
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %2, i8 noundef signext %220)
  br label %217

222:                                              ; preds = %217, %217, %217
  %223 = icmp eq i8 %220, 39
  %224 = getelementptr inbounds i8, ptr %218, i64 2
  %225 = select i1 %223, ptr %224, ptr %219
  br label %226

226:                                              ; preds = %81, %27, %1, %222, %213, %94, %60
  %227 = phi ptr [ %61, %60 ], [ %95, %94 ], [ %216, %213 ], [ %225, %222 ], [ %3, %1 ], [ %29, %27 ], [ %82, %81 ]
  store ptr %227, ptr %0, align 8
  %228 = load ptr, ptr %2, align 8
  %229 = icmp eq ptr %228, null
  %230 = select i1 %229, ptr @.serde_str, ptr %228
  %231 = getelementptr inbounds %serde_UpSerdeSB, ptr %2, i64 0, i32 1
  %232 = load i64, ptr %231, align 8
  %233 = add i64 %232, 1
  %234 = tail call noalias ptr @malloc(i64 noundef %233)
  %235 = icmp eq ptr %234, null
  br i1 %235, label %241, label %236

236:                                              ; preds = %226
  %237 = icmp eq i64 %232, 0
  br i1 %237, label %239, label %238

238:                                              ; preds = %236
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %234, ptr nonnull align 1 %230, i64 %232, i1 false)
  br label %239

239:                                              ; preds = %238, %236
  %240 = getelementptr inbounds i8, ptr %234, i64 %232
  store i8 0, ptr %240, align 1
  br label %241

241:                                              ; preds = %226, %239
  tail call void @free(ptr noundef %228)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %2)
  ret ptr %234
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_toml_write_key(ptr nocapture noundef %0, ptr nocapture noundef readonly %1) unnamed_addr {
  %3 = load i8, ptr %1, align 1
  %4 = icmp eq i8 %3, 0
  br i1 %4, label %21, label %5

5:                                                ; preds = %2, %15
  %6 = phi ptr [ %16, %15 ], [ %1, %2 ]
  %7 = phi i8 [ %17, %15 ], [ %3, %2 ]
  %8 = and i8 %7, -33
  %9 = add i8 %8, -65
  %10 = icmp ult i8 %9, 26
  %11 = add i8 %7, -48
  %12 = icmp ult i8 %11, 10
  %13 = or i1 %12, %10
  br i1 %13, label %15, label %14

14:                                               ; preds = %5
  switch i8 %7, label %21 [
    i8 95, label %15
    i8 45, label %15
  ]

15:                                               ; preds = %14, %14, %5
  %16 = getelementptr inbounds i8, ptr %6, i64 1
  %17 = load i8, ptr %16, align 1
  %18 = icmp eq i8 %17, 0
  br i1 %18, label %19, label %5

19:                                               ; preds = %15
  %20 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %1)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %1, i64 noundef %20)
  br label %31

21:                                               ; preds = %14, %2
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 34)
  br label %22

22:                                               ; preds = %28, %21
  %23 = phi ptr [ %1, %21 ], [ %30, %28 ]
  %24 = load i8, ptr %23, align 1
  switch i8 %24, label %28 [
    i8 0, label %25
    i8 34, label %26
    i8 92, label %26
  ]

25:                                               ; preds = %22
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 34)
  br label %31

26:                                               ; preds = %22, %22
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 92)
  %27 = load i8, ptr %23, align 1
  br label %28

28:                                               ; preds = %22, %26
  %29 = phi i8 [ %27, %26 ], [ %24, %22 ]
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %29)
  %30 = getelementptr inbounds i8, ptr %23, i64 1
  br label %22

31:                                               ; preds = %25, %19
  ret void
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_toml_write_inline(ptr noundef %0, ptr noundef readonly %1) unnamed_addr {
  %3 = alloca [32 x i8], align 16
  %4 = alloca [64 x i8], align 16
  %_sd_d0 = load i32, ptr @up_g_serde_enc_depth, align 4
  %_sd_ov = icmp sge i32 %_sd_d0, 128
  br i1 %_sd_ov, label %_sd_bail, label %_sd_go

_sd_bail:
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.40, i64 noundef 2)
  ret void

_sd_go:
  %_sd_d1 = add nsw i32 %_sd_d0, 1
  store i32 %_sd_d1, ptr @up_g_serde_enc_depth, align 4
  %5 = icmp eq ptr %1, null
  br i1 %5, label %8, label %6

6:                                                ; preds = %2
  %7 = load i8, ptr %1, align 8
  switch i8 %7, label %82 [
    i8 1, label %8
    i8 2, label %9
    i8 3, label %15
    i8 4, label %20
    i8 5, label %25
    i8 6, label %42
    i8 7, label %60
  ]

8:                                                ; preds = %6, %2
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.40, i64 noundef 2)
  br label %82

9:                                                ; preds = %6
  %10 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 1
  %11 = load i8, ptr %10, align 1
  %12 = icmp eq i8 %11, 0
  %13 = select i1 %12, ptr @.serde_str.12, ptr @.serde_str.11
  %14 = select i1 %12, i64 5, i64 4
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %13, i64 noundef %14)
  br label %82

15:                                               ; preds = %6
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %3)
  %16 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 2
  %17 = load i64, ptr %16, align 8
  %18 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %3, i64 noundef 32, ptr noundef nonnull @.serde_str.9, i64 noundef %17)
  %19 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %3)
  call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %3, i64 noundef %19)
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %3)
  br label %82

20:                                               ; preds = %6
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull %4)
  %21 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 3
  %22 = load double, ptr %21, align 8
  %23 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef nonnull dereferenceable(1) %4, i64 noundef 64, ptr noundef nonnull @.serde_str.10, double noundef %22)
  %24 = call i64 @strlen(ptr noundef nonnull dereferenceable(1) %4)
  call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %4, i64 noundef %24)
  call void @llvm.lifetime.end.p0(i64 64, ptr nonnull %4)
  br label %82

25:                                               ; preds = %6
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 34)
  %26 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 4
  %27 = load ptr, ptr %26, align 8
  %28 = icmp eq ptr %27, null
  %29 = select i1 %28, ptr @.serde_str, ptr %27
  br label %30

30:                                               ; preds = %40, %25
  %31 = phi ptr [ %29, %25 ], [ %41, %40 ]
  %32 = load i8, ptr %31, align 1
  switch i8 %32, label %39 [
    i8 0, label %33
    i8 34, label %34
    i8 92, label %35
    i8 10, label %36
    i8 13, label %37
    i8 9, label %38
  ]

33:                                               ; preds = %30
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 34)
  br label %82

34:                                               ; preds = %30
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.56, i64 noundef 2)
  br label %40

35:                                               ; preds = %30
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.57, i64 noundef 2)
  br label %40

36:                                               ; preds = %30
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.58, i64 noundef 2)
  br label %40

37:                                               ; preds = %30
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.59, i64 noundef 2)
  br label %40

38:                                               ; preds = %30
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.60, i64 noundef 2)
  br label %40

39:                                               ; preds = %30
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %32)
  br label %40

40:                                               ; preds = %34, %36, %38, %39, %37, %35
  %41 = getelementptr inbounds i8, ptr %31, i64 1
  br label %30

42:                                               ; preds = %6
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 91)
  %43 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 7
  %44 = load i64, ptr %43, align 8
  %45 = icmp sgt i64 %44, 0
  br i1 %45, label %46, label %48

46:                                               ; preds = %42
  %47 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 6
  br label %49

48:                                               ; preds = %53, %42
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 93)
  br label %82

49:                                               ; preds = %46, %53
  %50 = phi i64 [ 0, %46 ], [ %57, %53 ]
  %51 = icmp eq i64 %50, 0
  br i1 %51, label %53, label %52

52:                                               ; preds = %49
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.61, i64 noundef 2)
  br label %53

53:                                               ; preds = %52, %49
  %54 = load ptr, ptr %47, align 8
  %55 = getelementptr inbounds ptr, ptr %54, i64 %50
  %56 = load ptr, ptr %55, align 8
  tail call fastcc void @up_serde_int_toml_write_inline(ptr noundef %0, ptr noundef %56)
  %57 = add nuw nsw i64 %50, 1
  %58 = load i64, ptr %43, align 8
  %59 = icmp slt i64 %57, %58
  br i1 %59, label %49, label %48

60:                                               ; preds = %6
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.62, i64 noundef 2)
  %61 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 7
  %62 = load i64, ptr %61, align 8
  %63 = icmp sgt i64 %62, 0
  br i1 %63, label %64, label %67

64:                                               ; preds = %60
  %65 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 5
  %66 = getelementptr inbounds %serde_UpSerdeJNode, ptr %1, i64 0, i32 6
  br label %68

67:                                               ; preds = %72, %60
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.63, i64 noundef 2)
  br label %82

68:                                               ; preds = %64, %72
  %69 = phi i64 [ 0, %64 ], [ %79, %72 ]
  %70 = icmp eq i64 %69, 0
  br i1 %70, label %72, label %71

71:                                               ; preds = %68
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.61, i64 noundef 2)
  br label %72

72:                                               ; preds = %71, %68
  %73 = load ptr, ptr %65, align 8
  %74 = getelementptr inbounds ptr, ptr %73, i64 %69
  %75 = load ptr, ptr %74, align 8
  tail call fastcc void @up_serde_int_toml_write_key(ptr noundef %0, ptr noundef %75)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.22, i64 noundef 3)
  %76 = load ptr, ptr %66, align 8
  %77 = getelementptr inbounds ptr, ptr %76, i64 %69
  %78 = load ptr, ptr %77, align 8
  tail call fastcc void @up_serde_int_toml_write_inline(ptr noundef %0, ptr noundef %78)
  %79 = add nuw nsw i64 %69, 1
  %80 = load i64, ptr %61, align 8
  %81 = icmp slt i64 %79, %80
  br i1 %81, label %68, label %67

82:                                               ; preds = %6, %15, %33, %67, %48, %20, %8, %9
  store i32 %_sd_d0, ptr @up_g_serde_enc_depth, align 4
  ret void
}

; Function Attrs: nofree norecurse nosync nounwind optsize memory(argmem: read)
define internal fastcc i32 @up_serde_int_yaml_find_colon(ptr nocapture noundef readonly %0, i64 noundef %1) unnamed_addr {
  %3 = icmp eq i64 %1, 0
  br i1 %3, label %31, label %4

4:                                                ; preds = %2, %27
  %5 = phi i64 [ %29, %27 ], [ 0, %2 ]
  %6 = phi i32 [ %28, %27 ], [ 0, %2 ]
  %7 = getelementptr inbounds i8, ptr %0, i64 %5
  %8 = load i8, ptr %7, align 1
  switch i8 %8, label %15 [
    i8 34, label %9
    i8 39, label %9
  ]

9:                                                ; preds = %4, %4
  %10 = zext nneg i8 %8 to i32
  %11 = icmp eq i32 %6, %10
  %12 = icmp eq i32 %6, 0
  %13 = select i1 %12, i32 %10, i32 %6
  %14 = select i1 %11, i32 0, i32 %13
  br label %27

15:                                               ; preds = %4
  %16 = icmp eq i32 %6, 0
  br i1 %16, label %17, label %27

17:                                               ; preds = %15
  %18 = icmp eq i8 %8, 58
  br i1 %18, label %19, label %27

19:                                               ; preds = %17
  %20 = add nuw i64 %5, 1
  %21 = icmp eq i64 %20, %1
  br i1 %21, label %25, label %22

22:                                               ; preds = %19
  %23 = getelementptr inbounds i8, ptr %0, i64 %20
  %24 = load i8, ptr %23, align 1
  switch i8 %24, label %27 [
    i8 32, label %25
    i8 9, label %25
  ]

25:                                               ; preds = %22, %22, %19
  %26 = trunc i64 %5 to i32
  br label %31

27:                                               ; preds = %22, %9, %17, %15
  %28 = phi i32 [ %14, %9 ], [ %6, %15 ], [ 0, %17 ], [ 0, %22 ]
  %29 = add nuw i64 %5, 1
  %30 = icmp eq i64 %29, %1
  br i1 %30, label %31, label %4

31:                                               ; preds = %27, %2, %25
  %32 = phi i32 [ %26, %25 ], [ -1, %2 ], [ -1, %27 ]
  ret i32 %32
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_yaml_read_block_scalar(ptr nocapture noundef %0, i32 noundef %1, i32 noundef %2) unnamed_addr {
  %4 = alloca %serde_UpSerdeSB, align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %4)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %4, i8 0, i64 24, i1 false)
  %5 = getelementptr inbounds %serde_UpSerdeYCtx, ptr %0, i64 0, i32 2
  %6 = getelementptr inbounds %serde_UpSerdeYCtx, ptr %0, i64 0, i32 1
  %7 = load i64, ptr %5, align 8
  %8 = load i64, ptr %6, align 8
  %9 = icmp ult i64 %7, %8
  br i1 %9, label %10, label %48

10:                                               ; preds = %3
  %11 = getelementptr inbounds %serde_UpSerdeSB, ptr %4, i64 0, i32 1
  %12 = icmp eq i32 %2, 0
  %13 = select i1 %12, i8 10, i8 32
  br label %14

14:                                               ; preds = %10, %38
  %15 = phi i64 [ %7, %10 ], [ %40, %38 ]
  %16 = phi i32 [ -1, %10 ], [ %28, %38 ]
  %17 = load ptr, ptr %0, align 8
  %18 = getelementptr inbounds %serde_UpSerdeYLine, ptr %17, i64 %15
  %19 = load ptr, ptr %18, align 8
  %20 = getelementptr inbounds i8, ptr %18, i64 8
  %21 = load i64, ptr %20, align 8
  %22 = getelementptr inbounds i8, ptr %18, i64 16
  %23 = load i32, ptr %22, align 8
  %24 = icmp sgt i32 %23, %1
  %25 = load i64, ptr %11, align 8
  br i1 %24, label %26, label %45

26:                                               ; preds = %14
  %27 = icmp slt i32 %16, 0
  %28 = select i1 %27, i32 %23, i32 %16
  %29 = icmp eq i64 %25, 0
  br i1 %29, label %31, label %30

30:                                               ; preds = %26
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext %13)
  br label %31

31:                                               ; preds = %30, %26
  %32 = sub nsw i32 %23, %28
  %33 = icmp sgt i32 %32, 0
  br i1 %33, label %34, label %38

34:                                               ; preds = %31, %34
  %35 = phi i32 [ %36, %34 ], [ 0, %31 ]
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %4, i8 noundef signext 32)
  %36 = add nuw nsw i32 %35, 1
  %37 = icmp eq i32 %36, %32
  br i1 %37, label %38, label %34

38:                                               ; preds = %34, %31
  call fastcc void @up_serde_int_sb_mem(ptr noundef nonnull %4, ptr noundef %19, i64 noundef %21)
  %39 = load i64, ptr %5, align 8
  %40 = add i64 %39, 1
  store i64 %40, ptr %5, align 8
  %41 = load i64, ptr %6, align 8
  %42 = icmp ult i64 %40, %41
  br i1 %42, label %14, label %43

43:                                               ; preds = %38
  %44 = load i64, ptr %11, align 8
  br label %45

45:                                               ; preds = %14, %43
  %46 = phi i64 [ %44, %43 ], [ %25, %14 ]
  %47 = load ptr, ptr %4, align 8
  br label %48

48:                                               ; preds = %45, %3
  %49 = phi i64 [ %46, %45 ], [ 0, %3 ]
  %50 = phi ptr [ %47, %45 ], [ null, %3 ]
  %51 = icmp eq ptr %50, null
  %52 = select i1 %51, ptr @.serde_str, ptr %50
  %53 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %52, i64 noundef %49)
  tail call void @free(ptr noundef %50)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %4)
  ret ptr %53
}

@up_g_yaml_scalar_depth = internal thread_local global i32 0, align 4

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_yaml_parse_scalar(ptr noundef %0, ptr noundef %1, i64 noundef %2) unnamed_addr {
  %4 = alloca ptr, align 8
  %5 = alloca %serde_UpSerdeSB, align 8
  %6 = alloca ptr, align 8
  %yd_cur = load i32, ptr @up_g_yaml_scalar_depth, align 4
  %yd_over = icmp sge i32 %yd_cur, 128
  br i1 %yd_over, label %yd_bail, label %yd_enter

yd_bail:
  %yd_nil = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  ret ptr %yd_nil

yd_enter:
  %yd_next = add i32 %yd_cur, 1
  store i32 %yd_next, ptr @up_g_yaml_scalar_depth, align 4
  %7 = icmp eq i64 %2, 0
  br i1 %7, label %23, label %8

8:                                                ; preds = %yd_enter, %12
  %9 = phi ptr [ %13, %12 ], [ %1, %yd_enter ]
  %10 = phi i64 [ %14, %12 ], [ %2, %yd_enter ]
  %11 = load i8, ptr %9, align 1
  switch i8 %11, label %16 [
    i8 32, label %12
    i8 9, label %12
  ]

12:                                               ; preds = %8, %8
  %13 = getelementptr inbounds i8, ptr %9, i64 1
  %14 = add i64 %10, -1
  %15 = icmp eq i64 %14, 0
  br i1 %15, label %23, label %8

16:                                               ; preds = %8, %21
  %17 = phi i64 [ %18, %21 ], [ %10, %8 ]
  %18 = add i64 %17, -1
  %19 = getelementptr inbounds i8, ptr %9, i64 %18
  %20 = load i8, ptr %19, align 1
  switch i8 %20, label %25 [
    i8 32, label %21
    i8 9, label %21
  ]

21:                                               ; preds = %16, %16
  %22 = icmp eq i64 %18, 0
  br i1 %22, label %23, label %16

23:                                               ; preds = %12, %21, %3
  %24 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %396

25:                                               ; preds = %16
  %26 = load i8, ptr %9, align 1
  switch i8 %26, label %27 [
    i8 34, label %51
    i8 39, label %51
    i8 91, label %51
    i8 123, label %51
  ]

27:                                               ; preds = %25, %46
  %28 = phi i64 [ %47, %46 ], [ 0, %25 ]
  %29 = getelementptr inbounds i8, ptr %9, i64 %28
  %30 = load i8, ptr %29, align 1
  %31 = icmp eq i8 %30, 35
  br i1 %31, label %32, label %46

32:                                               ; preds = %27
  %33 = icmp eq i64 %28, 0
  br i1 %33, label %49, label %34

34:                                               ; preds = %32
  %35 = add i64 %28, -1
  %36 = getelementptr inbounds i8, ptr %9, i64 %35
  %37 = load i8, ptr %36, align 1
  switch i8 %37, label %46 [
    i8 32, label %38
    i8 9, label %38
  ]

38:                                               ; preds = %34, %34
  br label %39

39:                                               ; preds = %38, %44
  %40 = phi i64 [ %41, %44 ], [ %28, %38 ]
  %41 = add i64 %40, -1
  %42 = getelementptr inbounds i8, ptr %9, i64 %41
  %43 = load i8, ptr %42, align 1
  switch i8 %43, label %51 [
    i8 32, label %44
    i8 9, label %44
  ]

44:                                               ; preds = %39, %39
  %45 = icmp eq i64 %41, 0
  br i1 %45, label %49, label %39

46:                                               ; preds = %34, %27
  %47 = add nuw i64 %28, 1
  %48 = icmp ult i64 %47, %17
  br i1 %48, label %27, label %51

49:                                               ; preds = %32, %44
  %50 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %396

51:                                               ; preds = %46, %39, %25, %25, %25, %25
  %52 = phi i64 [ %17, %25 ], [ %17, %25 ], [ %17, %25 ], [ %17, %25 ], [ %40, %39 ], [ %17, %46 ]
  %53 = icmp eq i8 %26, 42
  %54 = icmp ne i64 %52, 1
  %55 = and i1 %53, %54
  br i1 %55, label %56, label %74

56:                                               ; preds = %51
  %57 = getelementptr inbounds %serde_UpSerdeYCtx, ptr %0, i64 0, i32 3
  %58 = load ptr, ptr %57, align 8
  %59 = icmp eq ptr %58, null
  br i1 %59, label %380, label %60

60:                                               ; preds = %56
  %61 = tail call noalias ptr @malloc(i64 noundef %52)
  %62 = icmp eq ptr %61, null
  br i1 %62, label %72, label %63

63:                                               ; preds = %60
  %64 = add i64 %52, -1
  %65 = getelementptr inbounds i8, ptr %9, i64 1
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %61, ptr nonnull align 1 %65, i64 %64, i1 false)
  %66 = getelementptr inbounds i8, ptr %61, i64 %64
  store i8 0, ptr %66, align 1
  br label %67

67:                                               ; preds = %60, %63
  %68 = tail call ptr @up_json_obj_find(ptr noundef nonnull %58, ptr noundef %61)
  tail call void @free(ptr noundef %61)
  %69 = icmp eq ptr %68, null
  br i1 %69, label %72, label %70

70:                                               ; preds = %67
  %71 = tail call ptr @up_json_clone_node(ptr noundef nonnull %68)
  br label %396

72:                                               ; preds = %67
  %73 = tail call ptr @up_json_alloc_node(i8 noundef signext 1)
  br label %396

74:                                               ; preds = %51
  %75 = icmp eq i8 %26, 38
  %76 = and i1 %75, %54
  br i1 %76, label %77, label %109

77:                                               ; preds = %74, %81
  %78 = phi i64 [ %82, %81 ], [ 1, %74 ]
  %79 = getelementptr inbounds i8, ptr %9, i64 %78
  %80 = load i8, ptr %79, align 1
  switch i8 %80, label %81 [
    i8 32, label %84
    i8 9, label %84
  ]

81:                                               ; preds = %77
  %82 = add nuw i64 %78, 1
  %83 = icmp eq i64 %82, %52
  br i1 %83, label %84, label %77

84:                                               ; preds = %81, %77, %77
  %85 = phi i64 [ %52, %81 ], [ %78, %77 ], [ %78, %77 ]
  %86 = getelementptr inbounds i8, ptr %9, i64 1
  %87 = add i64 %85, -1
  %88 = tail call noalias ptr @malloc(i64 noundef %85)
  %89 = icmp eq ptr %88, null
  br i1 %89, label %95, label %90

90:                                               ; preds = %84
  %91 = icmp eq i64 %87, 0
  br i1 %91, label %93, label %92

92:                                               ; preds = %90
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %88, ptr nonnull align 1 %86, i64 %87, i1 false)
  br label %93

93:                                               ; preds = %92, %90
  %94 = getelementptr inbounds i8, ptr %88, i64 %87
  store i8 0, ptr %94, align 1
  br label %95

95:                                               ; preds = %84, %93
  %96 = getelementptr inbounds i8, ptr %9, i64 %85
  %97 = sub i64 %52, %85
  %98 = icmp eq i64 %97, 0
  br i1 %98, label %162, label %99

99:                                               ; preds = %95
  %100 = getelementptr i8, ptr %9, i64 %52
  br label %101

101:                                              ; preds = %99, %105
  %102 = phi ptr [ %106, %105 ], [ %96, %99 ]
  %103 = phi i64 [ %107, %105 ], [ %97, %99 ]
  %104 = load i8, ptr %102, align 1
  switch i8 %104, label %109 [
    i8 32, label %105
    i8 9, label %105
  ]

105:                                              ; preds = %101, %101
  %106 = getelementptr inbounds i8, ptr %102, i64 1
  %107 = add i64 %103, -1
  %108 = icmp eq i64 %107, 0
  br i1 %108, label %162, label %101

109:                                              ; preds = %101, %74
  %110 = phi i8 [ %26, %74 ], [ %104, %101 ]
  %111 = phi ptr [ null, %74 ], [ %88, %101 ]
  %112 = phi i64 [ %52, %74 ], [ %103, %101 ]
  %113 = phi ptr [ %9, %74 ], [ %102, %101 ]
  %114 = icmp ugt i64 %112, 1
  br i1 %114, label %115, label %162

115:                                              ; preds = %109
  switch i8 %110, label %168 [
    i8 34, label %116
    i8 39, label %124
  ]

116:                                              ; preds = %115
  %117 = add i64 %112, -1
  %118 = getelementptr inbounds i8, ptr %113, i64 %117
  %119 = load i8, ptr %118, align 1
  %120 = icmp eq i8 %119, 34
  br i1 %120, label %121, label %162

121:                                              ; preds = %116
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %4)
  store ptr %113, ptr %4, align 8
  %122 = call fastcc ptr @up_serde_int_toml_parse_str(ptr noundef nonnull %4)
  %123 = tail call fastcc ptr @up_serde_int_jstr(ptr noundef %122)
  tail call void @free(ptr noundef %122)
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4)
  br label %385

124:                                              ; preds = %115
  %125 = add i64 %112, -1
  %126 = getelementptr inbounds i8, ptr %113, i64 %125
  %127 = load i8, ptr %126, align 1
  %128 = icmp eq i8 %127, 39
  br i1 %128, label %129, label %162

129:                                              ; preds = %124
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %5)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %5, i8 0, i64 24, i1 false)
  %130 = icmp eq i64 %112, 2
  br i1 %130, label %135, label %141

131:                                              ; preds = %157
  %132 = load ptr, ptr %5, align 8
  %133 = getelementptr inbounds %serde_UpSerdeSB, ptr %5, i64 0, i32 1
  %134 = load i64, ptr %133, align 8
  br label %135

135:                                              ; preds = %131, %129
  %136 = phi i64 [ %134, %131 ], [ 0, %129 ]
  %137 = phi ptr [ %132, %131 ], [ null, %129 ]
  %138 = icmp eq ptr %137, null
  %139 = select i1 %138, ptr @.serde_str, ptr %137
  %140 = tail call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %139, i64 noundef %136)
  tail call void @free(ptr noundef %137)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %5)
  br label %385

141:                                              ; preds = %129, %157
  %142 = phi i64 [ %158, %157 ], [ 2, %129 ]
  %143 = phi i64 [ %160, %157 ], [ 1, %129 ]
  %144 = getelementptr inbounds i8, ptr %113, i64 %143
  %145 = load i8, ptr %144, align 1
  %146 = icmp eq i8 %145, 39
  %147 = add i64 %143, 2
  %148 = icmp ult i64 %147, %112
  %149 = and i1 %148, %146
  br i1 %149, label %150, label %156

150:                                              ; preds = %141
  %151 = getelementptr inbounds i8, ptr %113, i64 %142
  %152 = load i8, ptr %151, align 1
  %153 = icmp eq i8 %152, 39
  br i1 %153, label %154, label %156

154:                                              ; preds = %150
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %5, i8 noundef signext 39)
  %155 = add i64 %142, 2
  br label %157

156:                                              ; preds = %150, %141
  call fastcc void @up_serde_int_sb_ch(ptr noundef nonnull %5, i8 noundef signext %145)
  br label %157

157:                                              ; preds = %154, %156
  %158 = phi i64 [ %155, %154 ], [ %147, %156 ]
  %159 = phi i64 [ %142, %154 ], [ %143, %156 ]
  %160 = add i64 %159, 1
  %161 = icmp ult i64 %158, %112
  br i1 %161, label %141, label %131

162:                                              ; preds = %105, %95, %116, %124, %109
  %163 = phi i1 [ true, %124 ], [ false, %109 ], [ true, %116 ], [ false, %95 ], [ false, %105 ]
  %164 = phi ptr [ %113, %124 ], [ %113, %109 ], [ %113, %116 ], [ %96, %95 ], [ %100, %105 ]
  %165 = phi i64 [ %112, %124 ], [ 1, %109 ], [ %112, %116 ], [ 0, %95 ], [ 0, %105 ]
  %166 = phi ptr [ %111, %124 ], [ %111, %109 ], [ %111, %116 ], [ %88, %95 ], [ %88, %105 ]
  %167 = load i8, ptr %164, align 1
  br label %168

168:                                              ; preds = %115, %162
  %169 = phi i8 [ %167, %162 ], [ %110, %115 ]
  %170 = phi i1 [ %163, %162 ], [ true, %115 ]
  %171 = phi ptr [ %164, %162 ], [ %113, %115 ]
  %172 = phi i64 [ %165, %162 ], [ %112, %115 ]
  %173 = phi ptr [ %166, %162 ], [ %111, %115 ]
  switch i8 %169, label %380 [
    i8 91, label %174
    i8 123, label %174
  ]

174:                                              ; preds = %168, %168
  %175 = add i64 %172, 1
  %176 = tail call noalias ptr @malloc(i64 noundef %175)
  %177 = icmp eq ptr %176, null
  br i1 %177, label %183, label %178

178:                                              ; preds = %174
  %179 = icmp eq i64 %172, 0
  br i1 %179, label %181, label %180

180:                                              ; preds = %178
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %176, ptr nonnull align 1 %171, i64 %172, i1 false)
  br label %181

181:                                              ; preds = %180, %178
  %182 = getelementptr inbounds i8, ptr %176, i64 %172
  store i8 0, ptr %182, align 1
  br label %183

183:                                              ; preds = %174, %181
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %6)
  store ptr %176, ptr %6, align 8
  %184 = call ptr @up_json_parse_value(ptr noundef nonnull %6, i32 noundef 0)
  %185 = icmp eq ptr %184, null
  br i1 %185, label %186, label %378

186:                                              ; preds = %183
  %187 = load i8, ptr %171, align 1
  %188 = icmp eq i8 %187, 91
  %189 = and i1 %170, %188
  br i1 %189, label %190, label %247

190:                                              ; preds = %186
  %191 = add i64 %172, -1
  %192 = getelementptr inbounds i8, ptr %171, i64 %191
  %193 = load i8, ptr %192, align 1
  %194 = icmp eq i8 %193, 93
  br i1 %194, label %195, label %376

195:                                              ; preds = %190
  %196 = call ptr @up_json_alloc_node(i8 noundef signext 6)
  %197 = icmp sgt i64 %172, 2
  br i1 %197, label %198, label %378

198:                                              ; preds = %195
  %199 = getelementptr inbounds i8, ptr %171, i64 1
  br label %200

200:                                              ; preds = %198, %244
  %201 = phi ptr [ %245, %244 ], [ %199, %198 ]
  br label %202

202:                                              ; preds = %200, %224
  %203 = phi i32 [ 0, %200 ], [ %226, %224 ]
  %204 = phi i32 [ 0, %200 ], [ %225, %224 ]
  %205 = phi ptr [ %201, %200 ], [ %227, %224 ]
  %206 = load i8, ptr %205, align 1
  switch i8 %206, label %213 [
    i8 34, label %207
    i8 39, label %207
  ]

207:                                              ; preds = %202, %202
  %208 = zext nneg i8 %206 to i32
  %209 = icmp eq i32 %204, %208
  %210 = icmp eq i32 %204, 0
  %211 = select i1 %210, i32 %208, i32 %204
  %212 = select i1 %209, i32 0, i32 %211
  br label %224

213:                                              ; preds = %202
  %214 = icmp eq i32 %204, 0
  br i1 %214, label %215, label %224

215:                                              ; preds = %213
  switch i8 %206, label %220 [
    i8 91, label %216
    i8 123, label %216
    i8 93, label %218
    i8 125, label %218
  ]

216:                                              ; preds = %215, %215
  %217 = add nsw i32 %203, 1
  br label %224

218:                                              ; preds = %215, %215
  %219 = add nsw i32 %203, -1
  br label %224

220:                                              ; preds = %215
  %221 = icmp eq i32 %203, 0
  br i1 %221, label %222, label %224

222:                                              ; preds = %220
  %223 = icmp eq i8 %206, 44
  br i1 %223, label %229, label %224

224:                                              ; preds = %213, %216, %220, %222, %218, %207
  %225 = phi i32 [ %212, %207 ], [ 0, %222 ], [ 0, %220 ], [ 0, %218 ], [ 0, %216 ], [ %204, %213 ]
  %226 = phi i32 [ %203, %207 ], [ 0, %222 ], [ %203, %220 ], [ %219, %218 ], [ %217, %216 ], [ %203, %213 ]
  %227 = getelementptr inbounds i8, ptr %205, i64 1
  %228 = icmp ult ptr %227, %192
  br i1 %228, label %202, label %229

229:                                              ; preds = %222, %224
  %230 = phi ptr [ %205, %222 ], [ %227, %224 ]
  %231 = phi i1 [ true, %222 ], [ false, %224 ]
  %232 = icmp ugt ptr %230, %201
  br i1 %232, label %233, label %238

233:                                              ; preds = %229
  %234 = ptrtoint ptr %230 to i64
  %235 = ptrtoint ptr %201 to i64
  %236 = sub i64 %234, %235
  %237 = call fastcc ptr @up_serde_int_yaml_parse_scalar(ptr noundef %0, ptr noundef %201, i64 noundef %236)
  call void @up_json_arr_append(ptr noundef %196, ptr noundef %237)
  br label %238

238:                                              ; preds = %233, %229
  br i1 %231, label %239, label %244

239:                                              ; preds = %238
  %240 = load i8, ptr %230, align 1
  %241 = icmp eq i8 %240, 44
  %242 = zext i1 %241 to i64
  %243 = getelementptr inbounds i8, ptr %230, i64 %242
  br label %244

244:                                              ; preds = %239, %238
  %245 = phi ptr [ %230, %238 ], [ %243, %239 ]
  %246 = icmp ult ptr %245, %192
  br i1 %246, label %200, label %378

247:                                              ; preds = %186
  %248 = icmp eq i8 %187, 123
  %249 = and i1 %170, %248
  br i1 %249, label %250, label %376

250:                                              ; preds = %247
  %251 = add i64 %172, -1
  %252 = getelementptr inbounds i8, ptr %171, i64 %251
  %253 = load i8, ptr %252, align 1
  %254 = icmp eq i8 %253, 125
  br i1 %254, label %255, label %376

255:                                              ; preds = %250
  %256 = call ptr @up_json_alloc_node(i8 noundef signext 7)
  %257 = icmp sgt i64 %172, 2
  br i1 %257, label %258, label %378

258:                                              ; preds = %255
  %259 = getelementptr inbounds i8, ptr %171, i64 1
  br label %260

260:                                              ; preds = %258, %373
  %261 = phi ptr [ %374, %373 ], [ %259, %258 ]
  %262 = ptrtoint ptr %261 to i64
  br label %263

263:                                              ; preds = %260, %285
  %264 = phi i32 [ 0, %260 ], [ %287, %285 ]
  %265 = phi i32 [ 0, %260 ], [ %286, %285 ]
  %266 = phi ptr [ %261, %260 ], [ %288, %285 ]
  %267 = load i8, ptr %266, align 1
  switch i8 %267, label %274 [
    i8 34, label %268
    i8 39, label %268
  ]

268:                                              ; preds = %263, %263
  %269 = zext nneg i8 %267 to i32
  %270 = icmp eq i32 %265, %269
  %271 = icmp eq i32 %265, 0
  %272 = select i1 %271, i32 %269, i32 %265
  %273 = select i1 %270, i32 0, i32 %272
  br label %285

274:                                              ; preds = %263
  %275 = icmp eq i32 %265, 0
  br i1 %275, label %276, label %285

276:                                              ; preds = %274
  switch i8 %267, label %281 [
    i8 91, label %277
    i8 123, label %277
    i8 93, label %279
    i8 125, label %279
  ]

277:                                              ; preds = %276, %276
  %278 = add nsw i32 %264, 1
  br label %285

279:                                              ; preds = %276, %276
  %280 = add nsw i32 %264, -1
  br label %285

281:                                              ; preds = %276
  %282 = icmp eq i32 %264, 0
  br i1 %282, label %283, label %285

283:                                              ; preds = %281
  %284 = icmp eq i8 %267, 44
  br i1 %284, label %290, label %285

285:                                              ; preds = %274, %277, %281, %283, %279, %268
  %286 = phi i32 [ %273, %268 ], [ 0, %283 ], [ 0, %281 ], [ 0, %279 ], [ 0, %277 ], [ %265, %274 ]
  %287 = phi i32 [ %264, %268 ], [ 0, %283 ], [ %264, %281 ], [ %280, %279 ], [ %278, %277 ], [ %264, %274 ]
  %288 = getelementptr inbounds i8, ptr %266, i64 1
  %289 = icmp ult ptr %288, %252
  br i1 %289, label %263, label %290

290:                                              ; preds = %283, %285
  %291 = phi ptr [ %266, %283 ], [ %288, %285 ]
  %292 = phi i1 [ true, %283 ], [ false, %285 ]
  %293 = ptrtoint ptr %291 to i64
  %294 = icmp ult ptr %261, %291
  br i1 %294, label %295, label %367

295:                                              ; preds = %290
  %296 = sub i64 %293, %262
  %297 = getelementptr i8, ptr %261, i64 %296
  br label %298

298:                                              ; preds = %295, %304
  %299 = phi ptr [ %305, %304 ], [ %261, %295 ]
  %300 = load i8, ptr %299, align 1
  %301 = icmp eq i8 %300, 58
  br i1 %301, label %302, label %304

302:                                              ; preds = %298
  %303 = icmp ult ptr %261, %299
  br i1 %303, label %307, label %316

304:                                              ; preds = %298
  %305 = getelementptr inbounds i8, ptr %299, i64 1
  %306 = icmp eq ptr %305, %297
  br i1 %306, label %367, label %298

307:                                              ; preds = %302, %310
  %308 = phi ptr [ %311, %310 ], [ %261, %302 ]
  %309 = load i8, ptr %308, align 1
  switch i8 %309, label %313 [
    i8 32, label %310
    i8 9, label %310
  ]

310:                                              ; preds = %307, %307
  %311 = getelementptr inbounds i8, ptr %308, i64 1
  %312 = icmp eq ptr %311, %299
  br i1 %312, label %313, label %307

313:                                              ; preds = %307, %310
  %314 = phi ptr [ %299, %310 ], [ %308, %307 ]
  %315 = ptrtoint ptr %314 to i64
  br label %316

316:                                              ; preds = %313, %302
  %317 = phi i64 [ %315, %313 ], [ %262, %302 ]
  %318 = phi ptr [ %314, %313 ], [ %261, %302 ]
  %319 = icmp ugt ptr %299, %318
  br i1 %319, label %320, label %329

320:                                              ; preds = %316
  %321 = sub i64 %317, %262
  %322 = getelementptr i8, ptr %261, i64 %321
  br label %323

323:                                              ; preds = %320, %327
  %324 = phi ptr [ %325, %327 ], [ %299, %320 ]
  %325 = getelementptr inbounds i8, ptr %324, i64 -1
  %326 = load i8, ptr %325, align 1
  switch i8 %326, label %329 [
    i8 32, label %327
    i8 9, label %327
  ]

327:                                              ; preds = %323, %323
  %328 = icmp ugt ptr %325, %318
  br i1 %328, label %323, label %329

329:                                              ; preds = %327, %323, %316
  %330 = phi ptr [ %299, %316 ], [ %324, %323 ], [ %322, %327 ]
  %331 = ptrtoint ptr %330 to i64
  %332 = sub i64 %331, %317
  %333 = icmp sgt i64 %332, 1
  br i1 %333, label %334, label %350

334:                                              ; preds = %329
  %335 = load i8, ptr %318, align 1
  switch i8 %335, label %350 [
    i8 34, label %336
    i8 39, label %340
  ]

336:                                              ; preds = %334
  %337 = getelementptr inbounds i8, ptr %330, i64 -1
  %338 = load i8, ptr %337, align 1
  %339 = icmp eq i8 %338, 34
  br i1 %339, label %344, label %350

340:                                              ; preds = %334
  %341 = getelementptr inbounds i8, ptr %330, i64 -1
  %342 = load i8, ptr %341, align 1
  %343 = icmp eq i8 %342, 39
  br i1 %343, label %344, label %350

344:                                              ; preds = %340, %336
  %345 = getelementptr inbounds i8, ptr %318, i64 1
  %346 = getelementptr inbounds i8, ptr %330, i64 -1
  %347 = ptrtoint ptr %346 to i64
  %348 = ptrtoint ptr %345 to i64
  %349 = sub i64 %347, %348
  br label %350

350:                                              ; preds = %334, %336, %344, %340, %329
  %351 = phi i64 [ %332, %334 ], [ %332, %336 ], [ %349, %344 ], [ %332, %340 ], [ %332, %329 ]
  %352 = phi ptr [ %318, %334 ], [ %318, %336 ], [ %345, %344 ], [ %318, %340 ], [ %318, %329 ]
  %353 = phi ptr [ %330, %334 ], [ %330, %336 ], [ %346, %344 ], [ %330, %340 ], [ %330, %329 ]
  %354 = add i64 %351, 1
  %355 = call noalias ptr @malloc(i64 noundef %354)
  %356 = icmp eq ptr %355, null
  br i1 %356, label %362, label %357

357:                                              ; preds = %350
  %358 = icmp eq ptr %353, %352
  br i1 %358, label %360, label %359

359:                                              ; preds = %357
  call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %355, ptr align 1 %352, i64 %351, i1 false)
  br label %360

360:                                              ; preds = %359, %357
  %361 = getelementptr inbounds i8, ptr %355, i64 %351
  store i8 0, ptr %361, align 1
  br label %362

362:                                              ; preds = %350, %360
  %363 = getelementptr inbounds i8, ptr %299, i64 1
  %364 = ptrtoint ptr %363 to i64
  %365 = sub i64 %293, %364
  %366 = call fastcc ptr @up_serde_int_yaml_parse_scalar(ptr noundef %0, ptr noundef nonnull %363, i64 noundef %365)
  call void @up_json_obj_set_node(ptr noundef %256, ptr noundef %355, ptr noundef %366)
  call void @free(ptr noundef %355)
  br label %367

367:                                              ; preds = %304, %290, %362
  br i1 %292, label %368, label %373

368:                                              ; preds = %367
  %369 = load i8, ptr %291, align 1
  %370 = icmp eq i8 %369, 44
  %371 = zext i1 %370 to i64
  %372 = getelementptr inbounds i8, ptr %291, i64 %371
  br label %373

373:                                              ; preds = %368, %367
  %374 = phi ptr [ %291, %367 ], [ %372, %368 ]
  %375 = icmp ult ptr %374, %252
  br i1 %375, label %260, label %378

376:                                              ; preds = %190, %250, %247
  %377 = call fastcc ptr @up_serde_int_jstr_n(ptr noundef nonnull %171, i64 noundef %172)
  br label %378

378:                                              ; preds = %373, %244, %255, %195, %376, %183
  %379 = phi ptr [ %184, %183 ], [ %377, %376 ], [ %196, %195 ], [ %256, %255 ], [ %196, %244 ], [ %256, %373 ]
  call void @free(ptr noundef %176)
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %6)
  br label %385

380:                                              ; preds = %56, %168
  %381 = phi ptr [ %173, %168 ], [ null, %56 ]
  %382 = phi i64 [ %172, %168 ], [ %52, %56 ]
  %383 = phi ptr [ %171, %168 ], [ %9, %56 ]
  %384 = tail call fastcc ptr @up_serde_int_infer_scalar(ptr noundef nonnull %383, i64 noundef %382)
  br label %385

385:                                              ; preds = %135, %380, %378, %121
  %386 = phi ptr [ %111, %121 ], [ %111, %135 ], [ %173, %378 ], [ %381, %380 ]
  %387 = phi ptr [ %123, %121 ], [ %140, %135 ], [ %379, %378 ], [ %384, %380 ]
  %388 = icmp eq ptr %386, null
  br i1 %388, label %396, label %389

389:                                              ; preds = %385
  %390 = getelementptr inbounds %serde_UpSerdeYCtx, ptr %0, i64 0, i32 3
  %391 = load ptr, ptr %390, align 8
  %392 = icmp eq ptr %391, null
  br i1 %392, label %395, label %393

393:                                              ; preds = %389
  %394 = call ptr @up_json_clone_node(ptr noundef %387)
  call void @up_json_obj_set_node(ptr noundef nonnull %391, ptr noundef nonnull %386, ptr noundef %394)
  br label %395

395:                                              ; preds = %393, %389
  call void @free(ptr noundef nonnull %386)
  br label %396

396:                                              ; preds = %385, %395, %70, %72, %49, %23
  %397 = phi ptr [ %24, %23 ], [ %50, %49 ], [ %71, %70 ], [ %73, %72 ], [ %387, %395 ], [ %387, %385 ]
  %yd_end = load i32, ptr @up_g_yaml_scalar_depth, align 4
  %yd_dec = sub i32 %yd_end, 1
  store i32 %yd_dec, ptr @up_g_yaml_scalar_depth, align 4
  ret ptr %397
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_yaml_write_str(ptr nocapture noundef %0, ptr noundef readonly %1) unnamed_addr {
  %3 = icmp eq ptr %1, null
  br i1 %3, label %7, label %4

4:                                                ; preds = %2
  %5 = load i8, ptr %1, align 1
  %6 = icmp eq i8 %5, 0
  br i1 %6, label %7, label %8

7:                                                ; preds = %4, %2
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.40, i64 noundef 2)
  br label %45

8:                                                ; preds = %4
  %9 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %1, ptr noundef nonnull dereferenceable(5) @.serde_str.11)
  %10 = icmp eq i32 %9, 0
  br i1 %10, label %20, label %11

11:                                               ; preds = %8
  %12 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %1, ptr noundef nonnull dereferenceable(6) @.serde_str.12)
  %13 = icmp eq i32 %12, 0
  br i1 %13, label %20, label %14

14:                                               ; preds = %11
  %15 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %1, ptr noundef nonnull dereferenceable(5) @.serde_str.41)
  %16 = icmp eq i32 %15, 0
  br i1 %16, label %20, label %17

17:                                               ; preds = %14
  %18 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %1, ptr noundef nonnull dereferenceable(2) @.serde_str.69)
  %19 = icmp ne i32 %18, 0
  br label %20

20:                                               ; preds = %17, %14, %11, %8
  %21 = phi i1 [ false, %14 ], [ false, %11 ], [ false, %8 ], [ %19, %17 ]
  switch i8 %5, label %22 [
    i8 32, label %32
    i8 45, label %32
    i8 91, label %32
    i8 123, label %32
    i8 35, label %32
    i8 38, label %32
    i8 42, label %32
    i8 34, label %32
    i8 39, label %32
  ]

22:                                               ; preds = %20
  br i1 %21, label %23, label %32

23:                                               ; preds = %22, %26
  %24 = phi i8 [ %28, %26 ], [ %5, %22 ]
  %25 = phi ptr [ %27, %26 ], [ %1, %22 ]
  switch i8 %24, label %26 [
    i8 58, label %32
    i8 35, label %32
    i8 10, label %32
    i8 13, label %32
    i8 9, label %32
  ]

26:                                               ; preds = %23
  %27 = getelementptr inbounds i8, ptr %25, i64 1
  %28 = load i8, ptr %27, align 1
  %29 = icmp eq i8 %28, 0
  br i1 %29, label %30, label %23

30:                                               ; preds = %26
  %31 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %1)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull %1, i64 noundef %31)
  br label %45

32:                                               ; preds = %23, %23, %23, %23, %23, %20, %20, %20, %20, %20, %20, %20, %20, %20, %22
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 34)
  br label %33

33:                                               ; preds = %43, %32
  %34 = phi ptr [ %1, %32 ], [ %44, %43 ]
  %35 = load i8, ptr %34, align 1
  switch i8 %35, label %42 [
    i8 0, label %36
    i8 34, label %37
    i8 92, label %38
    i8 10, label %39
    i8 13, label %40
    i8 9, label %41
  ]

36:                                               ; preds = %33
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext 34)
  br label %45

37:                                               ; preds = %33
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.56, i64 noundef 2)
  br label %43

38:                                               ; preds = %33
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.57, i64 noundef 2)
  br label %43

39:                                               ; preds = %33
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.58, i64 noundef 2)
  br label %43

40:                                               ; preds = %33
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.59, i64 noundef 2)
  br label %43

41:                                               ; preds = %33
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef nonnull @.serde_str.60, i64 noundef 2)
  br label %43

42:                                               ; preds = %33
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %35)
  br label %43

43:                                               ; preds = %37, %39, %41, %42, %40, %38
  %44 = getelementptr inbounds i8, ptr %34, i64 1
  br label %33

45:                                               ; preds = %30, %36, %7
  ret void
}

; Function Attrs: mustprogress nofree nounwind optsize willreturn memory(argmem: read)

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_be16(ptr nocapture noundef %0, i16 noundef zeroext %1) unnamed_addr {
  %3 = lshr i16 %1, 8
  %4 = trunc i16 %3 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %4)
  %5 = trunc i16 %1 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %5)
  ret void
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_be32(ptr nocapture noundef %0, i32 noundef %1) unnamed_addr {
  %3 = lshr i32 %1, 24
  %4 = trunc i32 %3 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %4)
  %5 = lshr i32 %1, 16
  %6 = trunc i32 %5 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %6)
  %7 = lshr i32 %1, 8
  %8 = trunc i32 %7 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %8)
  %9 = trunc i32 %1 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %9)
  ret void
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_be64(ptr nocapture noundef %0, i64 noundef %1) unnamed_addr {
  %3 = lshr i64 %1, 32
  %4 = trunc i64 %3 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %4)
  %5 = trunc i64 %1 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %5)
  ret void
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_mp_enc_str(ptr nocapture noundef %0, ptr nocapture noundef readonly %1, i64 noundef %2) unnamed_addr {
  %4 = icmp ult i64 %2, 32
  br i1 %4, label %5, label %8

5:                                                ; preds = %3
  %6 = trunc i64 %2 to i8
  %7 = or disjoint i8 %6, -96
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %7)
  br label %20

8:                                                ; preds = %3
  %9 = icmp ult i64 %2, 256
  br i1 %9, label %10, label %12

10:                                               ; preds = %8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -39)
  %11 = trunc i64 %2 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %11)
  br label %20

12:                                               ; preds = %8
  %13 = icmp ult i64 %2, 65536
  br i1 %13, label %14, label %18

14:                                               ; preds = %12
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -38)
  %15 = lshr i64 %2, 8
  %16 = trunc i64 %15 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %16)
  %17 = trunc i64 %2 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %17)
  br label %20

18:                                               ; preds = %12
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext -37)
  %19 = trunc i64 %2 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %19)
  br label %20

20:                                               ; preds = %10, %18, %14, %5
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %0, ptr noundef %1, i64 noundef %2)
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind optsize willreturn memory(argmem: read)
define internal fastcc i64 @up_serde_int_rd_be64(ptr nocapture noundef readonly %0) unnamed_addr {
  %2 = load i8, ptr %0, align 1
  %3 = zext i8 %2 to i64
  %4 = shl nuw nsw i64 %3, 24
  %5 = getelementptr inbounds i8, ptr %0, i64 1
  %6 = load i8, ptr %5, align 1
  %7 = zext i8 %6 to i64
  %8 = shl nuw nsw i64 %7, 16
  %9 = or disjoint i64 %8, %4
  %10 = getelementptr inbounds i8, ptr %0, i64 2
  %11 = load i8, ptr %10, align 1
  %12 = zext i8 %11 to i64
  %13 = shl nuw nsw i64 %12, 8
  %14 = or disjoint i64 %9, %13
  %15 = getelementptr inbounds i8, ptr %0, i64 3
  %16 = load i8, ptr %15, align 1
  %17 = zext i8 %16 to i64
  %18 = or disjoint i64 %14, %17
  %19 = shl nuw i64 %18, 32
  %20 = getelementptr inbounds i8, ptr %0, i64 4
  %21 = load i8, ptr %20, align 1
  %22 = zext i8 %21 to i64
  %23 = shl nuw nsw i64 %22, 24
  %24 = getelementptr inbounds i8, ptr %0, i64 5
  %25 = load i8, ptr %24, align 1
  %26 = zext i8 %25 to i64
  %27 = shl nuw nsw i64 %26, 16
  %28 = or disjoint i64 %27, %23
  %29 = getelementptr inbounds i8, ptr %0, i64 6
  %30 = load i8, ptr %29, align 1
  %31 = zext i8 %30 to i64
  %32 = shl nuw nsw i64 %31, 8
  %33 = getelementptr inbounds i8, ptr %0, i64 7
  %34 = load i8, ptr %33, align 1
  %35 = zext i8 %34 to i64
  %36 = or disjoint i64 %28, %19
  %37 = or disjoint i64 %36, %32
  %38 = or disjoint i64 %37, %35
  ret i64 %38
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_cbor_hdr(ptr nocapture noundef %0, i8 noundef zeroext %1, i64 noundef %2) unnamed_addr {
  %4 = shl i8 %1, 5
  %5 = icmp ult i64 %2, 24
  br i1 %5, label %6, label %9

6:                                                ; preds = %3
  %7 = trunc i64 %2 to i8
  %8 = or disjoint i8 %4, %7
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %8)
  br label %31

9:                                                ; preds = %3
  %10 = icmp ult i64 %2, 256
  br i1 %10, label %11, label %14

11:                                               ; preds = %9
  %12 = or disjoint i8 %4, 24
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %12)
  %13 = trunc i64 %2 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %13)
  br label %31

14:                                               ; preds = %9
  %15 = icmp ult i64 %2, 65536
  br i1 %15, label %16, label %21

16:                                               ; preds = %14
  %17 = or disjoint i8 %4, 25
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %17)
  %18 = lshr i64 %2, 8
  %19 = trunc i64 %18 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %19)
  %20 = trunc i64 %2 to i8
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %20)
  br label %31

21:                                               ; preds = %14
  %22 = icmp ult i64 %2, 4294967296
  br i1 %22, label %23, label %26

23:                                               ; preds = %21
  %24 = or disjoint i8 %4, 26
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %24)
  %25 = trunc i64 %2 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %25)
  br label %31

26:                                               ; preds = %21
  %27 = or disjoint i8 %4, 27
  tail call fastcc void @up_serde_int_sb_ch(ptr noundef %0, i8 noundef signext %27)
  %28 = lshr i64 %2, 32
  %29 = trunc i64 %28 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %29)
  %30 = trunc i64 %2 to i32
  tail call fastcc void @up_serde_int_be32(ptr noundef %0, i32 noundef %30)
  br label %31

31:                                               ; preds = %11, %23, %26, %16, %6
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind optsize willreturn memory(argmem: readwrite)
define internal fastcc noundef i32 @up_serde_int_cbor_read_arg(ptr nocapture noundef readonly %0, i64 noundef %1, ptr nocapture noundef %2, i8 noundef zeroext %3, ptr nocapture noundef writeonly %4) unnamed_addr {
  %6 = icmp ult i8 %3, 24
  br i1 %6, label %7, label %9

7:                                                ; preds = %5
  %8 = zext nneg i8 %3 to i64
  store i64 %8, ptr %4, align 8
  br label %67

9:                                                ; preds = %5
  switch i8 %3, label %67 [
    i8 24, label %10
    i8 25, label %18
    i8 26, label %33
    i8 27, label %58
  ]

10:                                               ; preds = %9
  %11 = load i64, ptr %2, align 8
  %12 = add i64 %11, 1
  %13 = icmp ugt i64 %12, %1
  br i1 %13, label %67, label %14

14:                                               ; preds = %10
  store i64 %12, ptr %2, align 8
  %15 = getelementptr inbounds i8, ptr %0, i64 %11
  %16 = load i8, ptr %15, align 1
  %17 = zext i8 %16 to i64
  store i64 %17, ptr %4, align 8
  br label %67

18:                                               ; preds = %9
  %19 = load i64, ptr %2, align 8
  %20 = add i64 %19, 2
  %21 = icmp ugt i64 %20, %1
  br i1 %21, label %67, label %22

22:                                               ; preds = %18
  %23 = getelementptr inbounds i8, ptr %0, i64 %19
  %24 = load i8, ptr %23, align 1
  %25 = zext i8 %24 to i64
  %26 = shl nuw nsw i64 %25, 8
  %27 = getelementptr inbounds i8, ptr %23, i64 1
  %28 = load i8, ptr %27, align 1
  %29 = zext i8 %28 to i64
  %30 = or disjoint i64 %26, %29
  store i64 %30, ptr %4, align 8
  %31 = load i64, ptr %2, align 8
  %32 = add i64 %31, 2
  store i64 %32, ptr %2, align 8
  br label %67

33:                                               ; preds = %9
  %34 = load i64, ptr %2, align 8
  %35 = add i64 %34, 4
  %36 = icmp ugt i64 %35, %1
  br i1 %36, label %67, label %37

37:                                               ; preds = %33
  %38 = getelementptr inbounds i8, ptr %0, i64 %34
  %39 = load i8, ptr %38, align 1
  %40 = zext i8 %39 to i64
  %41 = shl nuw nsw i64 %40, 24
  %42 = getelementptr inbounds i8, ptr %38, i64 1
  %43 = load i8, ptr %42, align 1
  %44 = zext i8 %43 to i64
  %45 = shl nuw nsw i64 %44, 16
  %46 = or disjoint i64 %45, %41
  %47 = getelementptr inbounds i8, ptr %38, i64 2
  %48 = load i8, ptr %47, align 1
  %49 = zext i8 %48 to i64
  %50 = shl nuw nsw i64 %49, 8
  %51 = or disjoint i64 %46, %50
  %52 = getelementptr inbounds i8, ptr %38, i64 3
  %53 = load i8, ptr %52, align 1
  %54 = zext i8 %53 to i64
  %55 = or disjoint i64 %51, %54
  store i64 %55, ptr %4, align 8
  %56 = load i64, ptr %2, align 8
  %57 = add i64 %56, 4
  store i64 %57, ptr %2, align 8
  br label %67

58:                                               ; preds = %9
  %59 = load i64, ptr %2, align 8
  %60 = add i64 %59, 8
  %61 = icmp ugt i64 %60, %1
  br i1 %61, label %67, label %62

62:                                               ; preds = %58
  %63 = getelementptr inbounds i8, ptr %0, i64 %59
  %64 = tail call fastcc i64 @up_serde_int_rd_be64(ptr noundef %63)
  store i64 %64, ptr %4, align 8
  %65 = load i64, ptr %2, align 8
  %66 = add i64 %65, 8
  store i64 %66, ptr %2, align 8
  br label %67

67:                                               ; preds = %9, %58, %33, %18, %10, %62, %37, %22, %14, %7
  %68 = phi i32 [ 1, %7 ], [ 1, %14 ], [ 1, %22 ], [ 1, %37 ], [ 1, %62 ], [ 0, %10 ], [ 0, %18 ], [ 0, %33 ], [ 0, %58 ], [ 0, %9 ]
  ret i32 %68
}

; Function Attrs: nounwind optsize
define internal fastcc i32 @up_serde_int_zip_has_entry(i64 noundef %0, ptr nocapture noundef readonly %1) unnamed_addr {
  %3 = tail call i64 @up_comp_zip_list(i64 noundef %0)
  %4 = tail call i64 @up_list_len(i64 noundef %3)
  %5 = icmp sgt i64 %4, 0
  br i1 %5, label %6, label %24

6:                                                ; preds = %2, %17
  %7 = phi i1 [ %19, %17 ], [ true, %2 ]
  %8 = phi i64 [ %18, %17 ], [ 0, %2 ]
  %9 = tail call ptr @up_list_elem_ptr_8(i64 noundef %3, i64 noundef %8, i32 noundef 0, i32 noundef 0)
  %10 = icmp eq ptr %9, null
  br i1 %10, label %17, label %11

11:                                               ; preds = %6
  %12 = load ptr, ptr %9, align 8
  %13 = icmp eq ptr %12, null
  br i1 %13, label %17, label %14

14:                                               ; preds = %11
  %15 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %12, ptr noundef nonnull dereferenceable(1) %1)
  %16 = icmp eq i32 %15, 0
  br i1 %16, label %21, label %17

17:                                               ; preds = %14, %11, %6
  %18 = add nuw nsw i64 %8, 1
  %19 = icmp slt i64 %18, %4
  %20 = icmp eq i64 %18, %4
  br i1 %20, label %21, label %6

21:                                               ; preds = %14, %17
  %22 = phi i1 [ %19, %17 ], [ %7, %14 ]
  %23 = zext i1 %22 to i32
  br label %24

24:                                               ; preds = %21, %2
  %25 = phi i32 [ 0, %2 ], [ %23, %21 ]
  ret i32 %25
}

; Function Attrs: nounwind optsize
define internal fastcc noalias noundef ptr @up_serde_int_zip_extract_str(i64 noundef %0, ptr noundef %1) unnamed_addr {
  %3 = tail call i64 @up_comp_zip_extract(i64 noundef %0, ptr noundef %1)
  %4 = tail call ptr @up_deref(i64 noundef %3, i32 noundef 2147483620, i32 noundef 0, i32 noundef 0)
  %5 = load ptr, ptr %4, align 8
  %6 = getelementptr inbounds %serde_UpSerdeBytes, ptr %4, i64 0, i32 1
  %7 = load i64, ptr %6, align 8
  %8 = add i64 %7, 1
  %9 = tail call noalias ptr @malloc(i64 noundef %8)
  %10 = icmp eq ptr %9, null
  br i1 %10, label %16, label %11

11:                                               ; preds = %2
  %12 = icmp eq i64 %7, 0
  br i1 %12, label %14, label %13

13:                                               ; preds = %11
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %9, ptr align 1 %5, i64 %7, i1 false)
  br label %14

14:                                               ; preds = %13, %11
  %15 = getelementptr inbounds i8, ptr %9, i64 %7
  store i8 0, ptr %15, align 1
  br label %16

16:                                               ; preds = %2, %14
  ret ptr %9
}

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_xml_collect_text(ptr noundef %0, ptr nocapture noundef %1, i32 noundef %depth) unnamed_addr {
  %d_ov = icmp sge i32 %depth, 128
  %3 = icmp eq ptr %0, null
  %skip0 = or i1 %d_ov, %3
  br i1 %skip0, label %39, label %4

4:                                                ; preds = %2
  %5 = load i8, ptr %0, align 8
  %6 = icmp eq i8 %5, 7
  br i1 %6, label %7, label %39

7:                                                ; preds = %4
  %8 = tail call ptr @up_json_obj_find(ptr noundef nonnull %0, ptr noundef nonnull @.serde_str.49)
  %9 = icmp eq ptr %8, null
  br i1 %9, label %19, label %10

10:                                               ; preds = %7
  %11 = load i8, ptr %8, align 8
  %12 = icmp eq i8 %11, 5
  br i1 %12, label %13, label %19

13:                                               ; preds = %10
  %14 = getelementptr inbounds %serde_UpSerdeJNode, ptr %8, i64 0, i32 4
  %15 = load ptr, ptr %14, align 8
  %16 = icmp eq ptr %15, null
  br i1 %16, label %19, label %17

17:                                               ; preds = %13
  %18 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %15)
  tail call fastcc void @up_serde_int_sb_mem(ptr noundef %1, ptr noundef nonnull %15, i64 noundef %18)
  br label %19

19:                                               ; preds = %17, %13, %10, %7
  %20 = tail call ptr @up_json_obj_find(ptr noundef nonnull %0, ptr noundef nonnull @.serde_str.50)
  %21 = icmp eq ptr %20, null
  br i1 %21, label %39, label %22

22:                                               ; preds = %19
  %23 = load i8, ptr %20, align 8
  %24 = icmp eq i8 %23, 6
  br i1 %24, label %25, label %39

25:                                               ; preds = %22
  %26 = getelementptr inbounds %serde_UpSerdeJNode, ptr %20, i64 0, i32 7
  %27 = load i64, ptr %26, align 8
  %28 = icmp sgt i64 %27, 0
  br i1 %28, label %29, label %39

29:                                               ; preds = %25
  %30 = getelementptr inbounds %serde_UpSerdeJNode, ptr %20, i64 0, i32 6
  br label %31

31:                                               ; preds = %29, %31
  %32 = phi i64 [ 0, %29 ], [ %36, %31 ]
  %33 = load ptr, ptr %30, align 8
  %34 = getelementptr inbounds ptr, ptr %33, i64 %32
  %35 = load ptr, ptr %34, align 8
  %next_d = add nsw i32 %depth, 1
  tail call fastcc void @up_serde_int_xml_collect_text(ptr noundef %35, ptr noundef %1, i32 noundef %next_d)
  %36 = add nuw nsw i64 %32, 1
  %37 = load i64, ptr %26, align 8
  %38 = icmp slt i64 %36, %37
  br i1 %38, label %31, label %39

39:                                               ; preds = %31, %25, %19, %22, %2, %4
  ret void
}

; Function Attrs: nounwind optsize
define internal fastcc nonnull ptr @up_serde_int_xml_attr(ptr noundef %0, ptr noundef %1) unnamed_addr {
  %3 = tail call ptr @up_json_obj_find(ptr noundef %0, ptr noundef nonnull @.serde_str.48)
  %4 = icmp eq ptr %3, null
  br i1 %4, label %19, label %5

5:                                                ; preds = %2
  %6 = load i8, ptr %3, align 8
  %7 = icmp eq i8 %6, 7
  br i1 %7, label %8, label %19

8:                                                ; preds = %5
  %9 = tail call ptr @up_json_obj_find(ptr noundef nonnull %3, ptr noundef %1)
  %10 = icmp eq ptr %9, null
  br i1 %10, label %19, label %11

11:                                               ; preds = %8
  %12 = load i8, ptr %9, align 8
  %13 = icmp eq i8 %12, 5
  br i1 %13, label %14, label %19

14:                                               ; preds = %11
  %15 = getelementptr inbounds %serde_UpSerdeJNode, ptr %9, i64 0, i32 4
  %16 = load ptr, ptr %15, align 8
  %17 = icmp eq ptr %16, null
  %18 = select i1 %17, ptr @.serde_str, ptr %16
  br label %19

19:                                               ; preds = %14, %11, %8, %2, %5
  %20 = phi ptr [ @.serde_str, %5 ], [ @.serde_str, %2 ], [ @.serde_str, %11 ], [ @.serde_str, %8 ], [ %18, %14 ]
  ret ptr %20
}

; Function Attrs: nounwind optsize
define internal fastcc ptr @up_serde_int_xml_find_child(ptr noundef %0, ptr nocapture noundef readonly %1) unnamed_addr {
  %3 = icmp eq ptr %0, null
  br i1 %3, label %44, label %4

4:                                                ; preds = %2
  %5 = load i8, ptr %0, align 8
  %6 = icmp eq i8 %5, 7
  br i1 %6, label %7, label %44

7:                                                ; preds = %4
  %8 = tail call ptr @up_json_obj_find(ptr noundef nonnull %0, ptr noundef nonnull @.serde_str.50)
  %9 = icmp eq ptr %8, null
  br i1 %9, label %44, label %10

10:                                               ; preds = %7
  %11 = load i8, ptr %8, align 8
  %12 = icmp eq i8 %11, 6
  br i1 %12, label %13, label %44

13:                                               ; preds = %10
  %14 = getelementptr inbounds %serde_UpSerdeJNode, ptr %8, i64 0, i32 7
  %15 = load i64, ptr %14, align 8
  %16 = icmp sgt i64 %15, 0
  br i1 %16, label %17, label %44

17:                                               ; preds = %13
  %18 = getelementptr inbounds %serde_UpSerdeJNode, ptr %8, i64 0, i32 6
  br label %19

19:                                               ; preds = %17, %40
  %20 = phi i64 [ 0, %17 ], [ %41, %40 ]
  %21 = load ptr, ptr %18, align 8
  %22 = getelementptr inbounds ptr, ptr %21, i64 %20
  %23 = load ptr, ptr %22, align 8
  %24 = tail call ptr @up_json_obj_find(ptr noundef %23, ptr noundef nonnull @.serde_str.46)
  %25 = icmp eq ptr %24, null
  br i1 %25, label %40, label %26

26:                                               ; preds = %19
  %27 = load i8, ptr %24, align 8
  %28 = icmp eq i8 %27, 5
  br i1 %28, label %29, label %40

29:                                               ; preds = %26
  %30 = getelementptr inbounds %serde_UpSerdeJNode, ptr %24, i64 0, i32 4
  %31 = load ptr, ptr %30, align 8
  %32 = icmp eq ptr %31, null
  br i1 %32, label %40, label %33

33:                                               ; preds = %29
  %34 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %31, ptr noundef nonnull dereferenceable(1) %1)
  %35 = icmp eq i32 %34, 0
  br i1 %35, label %36, label %40

36:                                               ; preds = %33
  %37 = load ptr, ptr %18, align 8
  %38 = getelementptr inbounds ptr, ptr %37, i64 %20
  %39 = load ptr, ptr %38, align 8
  br label %44

40:                                               ; preds = %33, %29, %26, %19
  %41 = add nuw nsw i64 %20, 1
  %42 = load i64, ptr %14, align 8
  %43 = icmp slt i64 %41, %42
  br i1 %43, label %19, label %44

44:                                               ; preds = %40, %13, %36, %10, %7, %2, %4
  %45 = phi ptr [ null, %4 ], [ null, %2 ], [ null, %10 ], [ null, %7 ], [ %39, %36 ], [ null, %13 ], [ null, %40 ]
  ret ptr %45
}

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: optsize

; Function Attrs: nounwind optsize
define internal fastcc void @up_serde_int_xlsx_add_zip(i64 noundef %0, i64 noundef %1, ptr noundef %2, ptr nocapture noundef readonly %3) unnamed_addr {
  %5 = tail call ptr @up_list_push_slot(i64 noundef %0, i32 noundef 0, i32 noundef 0)
  %6 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %2)
  %7 = tail call ptr @up_str_copy_scope(ptr noundef %2, i64 noundef %6)
  store ptr %7, ptr %5, align 8
  %8 = tail call ptr @up_list_push_slot(i64 noundef %1, i32 noundef 0, i32 noundef 0)
  %9 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %3)
  %10 = tail call fastcc i64 @up_serde_int_bytes_from(ptr noundef %3, i64 noundef %9)
  store i64 %10, ptr %8, align 8
  ret void
}

; Function Attrs: optsize

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32)



