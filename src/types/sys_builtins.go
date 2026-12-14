package types

import (
	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/token"
)

// BuiltinSysMethod describes a built-in static or instance method on a systems class.
type BuiltinSysMethod struct {
	Owner          string
	Name           string
	IsStatic       bool
	Params         []*Type
	ReturnType     *Type
	LLVMFunc       string
	AsyncStartLLVM string // non-blocking io_uring start function for `up asyncio.*`
}

type BuiltinSysClass struct {
	Name        string
	IsSyncShare bool // true for Atomic, Lock, Chan (safe to pass across `up` parallel tasks)
	IsValueType bool // true for Simd (<4 x double>)
	IsMetaPtr   bool // true for TypeInfo (static .rodata metadata pointer)
	CtorParams  []*Type
	CtorLLVM    string
	StaticMap   map[string]*BuiltinSysMethod
	MethodMap   map[string]*BuiltinSysMethod
}

var BuiltinSysClasses map[string]*BuiltinSysClass
var BuiltinStringMethods map[string]*BuiltinSysMethod

func init() {
	tSimd := ClassOf("Simd")
	tAtomic := ClassOf("Atomic")
	tLock := ClassOf("Lock")
	tFile := ClassOf("File")
	tIoRing := ClassOf("IoRing")
	tTcpStream := ClassOf("TcpStream")
	tHttpRequest := ClassOf("HttpRequest")
	tPipe := ClassOf("Pipe")
	tCancelToken := ClassOf("CancelToken")
	tFlowGroup := ClassOf("FlowGroup")
	tStrBuf := ClassOf("StrBuf")
	tJson := ClassOf("Json")
	tRwLock := ClassOf("RwLock")
	tDate := ClassOf("Date")
	tBytes := ClassOf("Bytes")
	tScheduler := ClassOf("Scheduler")
	tStrList := ListOf(TypeString)

	BuiltinStringMethods = map[string]*BuiltinSysMethod{
		"len":         {Owner: "str", Name: "len", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_str_len"},
		"contains":    {Owner: "str", Name: "contains", Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_str_contains"},
		"starts_with": {Owner: "str", Name: "starts_with", Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_str_starts_with"},
		"startsWith":  {Owner: "str", Name: "starts_with", Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_str_starts_with"},
		"ends_with":   {Owner: "str", Name: "ends_with", Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_str_ends_with"},
		"endsWith":    {Owner: "str", Name: "ends_with", Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_str_ends_with"},
		"index_of":    {Owner: "str", Name: "index_of", Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_str_index_of"},
		"indexOf":     {Owner: "str", Name: "index_of", Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_str_index_of"},
		"slice":       {Owner: "str", Name: "slice", Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_str_slice"},
		"byte_at":     {Owner: "str", Name: "byte_at", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_str_byte_at_i64"},
		"byteAt":      {Owner: "str", Name: "byte_at", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_str_byte_at_i64"},
		"trim":        {Owner: "str", Name: "trim", Params: nil, ReturnType: TypeString, LLVMFunc: "up_str_trim"},
		"replace":     {Owner: "str", Name: "replace", Params: []*Type{TypeString, TypeString}, ReturnType: TypeString, LLVMFunc: "up_str_replace"},
		"split":       {Owner: "str", Name: "split", Params: []*Type{TypeString}, ReturnType: tStrList, LLVMFunc: "up_str_split"},
		"to_upper":    {Owner: "str", Name: "to_upper", Params: nil, ReturnType: TypeString, LLVMFunc: "up_str_to_upper"},
		"toUpper":     {Owner: "str", Name: "to_upper", Params: nil, ReturnType: TypeString, LLVMFunc: "up_str_to_upper"},
		"to_lower":    {Owner: "str", Name: "to_lower", Params: nil, ReturnType: TypeString, LLVMFunc: "up_str_to_lower"},
		"toLower":     {Owner: "str", Name: "to_lower", Params: nil, ReturnType: TypeString, LLVMFunc: "up_str_to_lower"},
		"to_int":      {Owner: "str", Name: "to_int", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_str_to_int"},
		"toInt":       {Owner: "str", Name: "to_int", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_str_to_int"},
		"to_float":    {Owner: "str", Name: "to_float", Params: nil, ReturnType: TypeFloat, LLVMFunc: "up_str_to_float"},
		"toFloat":     {Owner: "str", Name: "to_float", Params: nil, ReturnType: TypeFloat, LLVMFunc: "up_str_to_float"},
		"to_bytes":      {Owner: "str", Name: "to_bytes", Params: nil, ReturnType: tBytes, LLVMFunc: "up_bytes_from_str"},
		"toBytes":       {Owner: "str", Name: "to_bytes", Params: nil, ReturnType: tBytes, LLVMFunc: "up_bytes_from_str"},
		"trim_start":    {Owner: "str", Name: "trim_start", Params: nil, ReturnType: TypeString, LLVMFunc: "up_str_trim_start"},
		"trimStart":     {Owner: "str", Name: "trim_start", Params: nil, ReturnType: TypeString, LLVMFunc: "up_str_trim_start"},
		"trim_end":      {Owner: "str", Name: "trim_end", Params: nil, ReturnType: TypeString, LLVMFunc: "up_str_trim_end"},
		"trimEnd":       {Owner: "str", Name: "trim_end", Params: nil, ReturnType: TypeString, LLVMFunc: "up_str_trim_end"},
		"last_index_of": {Owner: "str", Name: "last_index_of", Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_str_last_index_of"},
		"lastIndexOf":   {Owner: "str", Name: "last_index_of", Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_str_last_index_of"},
		"strip_prefix":  {Owner: "str", Name: "strip_prefix", Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_str_strip_prefix"},
		"stripPrefix":   {Owner: "str", Name: "strip_prefix", Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_str_strip_prefix"},
		"strip_suffix":  {Owner: "str", Name: "strip_suffix", Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_str_strip_suffix"},
		"stripSuffix":   {Owner: "str", Name: "strip_suffix", Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_str_strip_suffix"},
		"repeat":        {Owner: "str", Name: "repeat", Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_strings_repeat"},
		"pad_left":      {Owner: "str", Name: "pad_left", Params: []*Type{TypeInt, TypeString}, ReturnType: TypeString, LLVMFunc: "up_strings_pad_left"},
		"padLeft":       {Owner: "str", Name: "pad_left", Params: []*Type{TypeInt, TypeString}, ReturnType: TypeString, LLVMFunc: "up_strings_pad_left"},
		"pad_right":     {Owner: "str", Name: "pad_right", Params: []*Type{TypeInt, TypeString}, ReturnType: TypeString, LLVMFunc: "up_strings_pad_right"},
		"padRight":      {Owner: "str", Name: "pad_right", Params: []*Type{TypeInt, TypeString}, ReturnType: TypeString, LLVMFunc: "up_strings_pad_right"},
		"lines":         {Owner: "str", Name: "lines", Params: nil, ReturnType: tStrList, LLVMFunc: "up_str_lines"},
		"chars":         {Owner: "str", Name: "chars", Params: nil, ReturnType: tStrList, LLVMFunc: "up_str_chars"},
	}

	BuiltinSysClasses = map[string]*BuiltinSysClass{
		"Simd": {
			Name:        "Simd",
			IsValueType: true,
			CtorParams:  []*Type{TypeFloat, TypeFloat, TypeFloat, TypeFloat},
			CtorLLVM:    "up_simd_make",
			StaticMap: map[string]*BuiltinSysMethod{
				"splat": {Owner: "Simd", Name: "splat", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: tSimd, LLVMFunc: "up_simd_splat"},
			},
			MethodMap: map[string]*BuiltinSysMethod{
				"add":   {Owner: "Simd", Name: "add", Params: []*Type{tSimd}, ReturnType: tSimd, LLVMFunc: "up_simd_add"},
				"sub":   {Owner: "Simd", Name: "sub", Params: []*Type{tSimd}, ReturnType: tSimd, LLVMFunc: "up_simd_sub"},
				"mul":   {Owner: "Simd", Name: "mul", Params: []*Type{tSimd}, ReturnType: tSimd, LLVMFunc: "up_simd_mul"},
				"div":   {Owner: "Simd", Name: "div", Params: []*Type{tSimd}, ReturnType: tSimd, LLVMFunc: "up_simd_div"},
				"scale": {Owner: "Simd", Name: "scale", Params: []*Type{TypeFloat}, ReturnType: tSimd, LLVMFunc: "up_simd_scale"},
				"dot":   {Owner: "Simd", Name: "dot", Params: []*Type{tSimd}, ReturnType: TypeFloat, LLVMFunc: "up_simd_dot"},
				"sum":   {Owner: "Simd", Name: "sum", Params: nil, ReturnType: TypeFloat, LLVMFunc: "up_simd_sum"},
				"lane":  {Owner: "Simd", Name: "lane", Params: []*Type{TypeInt}, ReturnType: TypeFloat, LLVMFunc: "up_simd_lane"},
				"fma":   {Owner: "Simd", Name: "fma", Params: []*Type{tSimd, tSimd}, ReturnType: tSimd, LLVMFunc: "up_simd_fma"},
				"relu":  {Owner: "Simd", Name: "relu", Params: nil, ReturnType: tSimd, LLVMFunc: "up_simd_relu"},
				"clamp": {Owner: "Simd", Name: "clamp", Params: []*Type{TypeFloat, TypeFloat}, ReturnType: tSimd, LLVMFunc: "up_simd_clamp"},
				"sqrt":  {Owner: "Simd", Name: "sqrt", Params: nil, ReturnType: tSimd, LLVMFunc: "up_simd_sqrt"},
				"abs":   {Owner: "Simd", Name: "abs", Params: nil, ReturnType: tSimd, LLVMFunc: "up_simd_abs"},
				"max":   {Owner: "Simd", Name: "max", Params: []*Type{tSimd}, ReturnType: tSimd, LLVMFunc: "up_simd_max"},
				"min":   {Owner: "Simd", Name: "min", Params: []*Type{tSimd}, ReturnType: tSimd, LLVMFunc: "up_simd_min"},
				"norm":  {Owner: "Simd", Name: "norm", Params: nil, ReturnType: TypeFloat, LLVMFunc: "up_simd_norm"},
			},
		},
		"Atomic": {
			Name:        "Atomic",
			IsSyncShare: true,
			CtorParams:  []*Type{TypeInt},
			CtorLLVM:    "up_atomic_new",
			StaticMap:   map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"load":  {Owner: "Atomic", Name: "load", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_atomic_load"},
				"get":   {Owner: "Atomic", Name: "get", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_atomic_load"},
				"store": {Owner: "Atomic", Name: "store", Params: []*Type{TypeInt}, ReturnType: tAtomic, LLVMFunc: "up_atomic_store"},
				"add":   {Owner: "Atomic", Name: "add", Params: []*Type{TypeInt}, ReturnType: tAtomic, LLVMFunc: "up_atomic_add"},
				"sub":   {Owner: "Atomic", Name: "sub", Params: []*Type{TypeInt}, ReturnType: tAtomic, LLVMFunc: "up_atomic_sub"},
				"inc":   {Owner: "Atomic", Name: "inc", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_atomic_inc"},
				"dec":   {Owner: "Atomic", Name: "dec", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_atomic_dec"},
				"min":   {Owner: "Atomic", Name: "min", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_atomic_min"},
				"max":   {Owner: "Atomic", Name: "max", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_atomic_max"},
				"swap":  {Owner: "Atomic", Name: "swap", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_atomic_swap"},
				"cas":   {Owner: "Atomic", Name: "cas", Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_atomic_cas"},
			},
		},
		"Lock": {
			Name:        "Lock",
			IsSyncShare: true,
			CtorParams:  []*Type{},
			CtorLLVM:    "up_lock_new",
			StaticMap:   map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"lock":     {Owner: "Lock", Name: "lock", Params: nil, ReturnType: tLock, LLVMFunc: "up_lock_acquire"},
				"unlock":   {Owner: "Lock", Name: "unlock", Params: nil, ReturnType: tLock, LLVMFunc: "up_lock_release"},
				"try_lock": {Owner: "Lock", Name: "try_lock", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_lock_try"},
			},
		},
		"File": {
			Name:      "File",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"write":    {Owner: "File", Name: "write", Params: []*Type{TypeString}, ReturnType: tFile, LLVMFunc: "up_file_write"},
				"read":     {Owner: "File", Name: "read", Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_file_read"},
				"seek":     {Owner: "File", Name: "seek", Params: []*Type{TypeInt}, ReturnType: tFile, LLVMFunc: "up_file_seek"},
				"tell":     {Owner: "File", Name: "tell", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_file_tell"},
				"seek_cur": {Owner: "File", Name: "seek_cur", Params: []*Type{TypeInt}, ReturnType: tFile, LLVMFunc: "up_file_seek_cur"},
				"seek_end": {Owner: "File", Name: "seek_end", Params: []*Type{TypeInt}, ReturnType: tFile, LLVMFunc: "up_file_seek_end"},
				"flush":    {Owner: "File", Name: "flush", Params: nil, ReturnType: tFile, LLVMFunc: "up_file_flush"},
				"size":     {Owner: "File", Name: "size", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_file_size"},
				"fd":       {Owner: "File", Name: "fd", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_file_fd"},
				"copy_to":  {Owner: "File", Name: "copy_to", Params: []*Type{tFile}, ReturnType: TypeInt, LLVMFunc: "up_file_copy_to"},
				"close":    {Owner: "File", Name: "close", Params: nil, ReturnType: TypeNil, LLVMFunc: "up_fd_deinit"},
			},
		},
		"IoRing": {
			Name:       "IoRing",
			CtorParams: []*Type{TypeInt},
			CtorLLVM:   "up_uring_new",
			StaticMap:  map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"prep_nop":    {Owner: "IoRing", Name: "prep_nop", Params: []*Type{TypeInt}, ReturnType: tIoRing, LLVMFunc: "up_uring_prep_nop"},
				"prep_write":  {Owner: "IoRing", Name: "prep_write", Params: []*Type{tFile, TypeString, TypeInt}, ReturnType: tIoRing, LLVMFunc: "up_uring_prep_write"},
				"prep_read":   {Owner: "IoRing", Name: "prep_read", Params: []*Type{tFile, TypeInt, TypeInt}, ReturnType: tIoRing, LLVMFunc: "up_uring_prep_read"},
				"submit":      {Owner: "IoRing", Name: "submit", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_uring_submit"},
				"wait":        {Owner: "IoRing", Name: "wait", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_uring_wait"},
				"last_result": {Owner: "IoRing", Name: "last_result", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_uring_last_res"},
				"read_result": {Owner: "IoRing", Name: "read_result", Params: nil, ReturnType: TypeString, LLVMFunc: "up_uring_read_str"},
				"close":       {Owner: "IoRing", Name: "close", Params: nil, ReturnType: TypeNil, LLVMFunc: "up_uring_cleanup"},
			},
		},
		"TcpListener": {
			Name:      "TcpListener",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"port":   {Owner: "TcpListener", Name: "port", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_tcp_port"},
				"accept": {Owner: "TcpListener", Name: "accept", Params: nil, ReturnType: tTcpStream, LLVMFunc: "up_tcp_accept"},
				"close":  {Owner: "TcpListener", Name: "close", Params: nil, ReturnType: TypeNil, LLVMFunc: "up_fd_deinit"},
			},
		},
		"TcpStream": {
			Name:      "TcpStream",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"write":     {Owner: "TcpStream", Name: "write", Params: []*Type{TypeString}, ReturnType: tTcpStream, LLVMFunc: "up_tcp_write"},
				"read":      {Owner: "TcpStream", Name: "read", Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_tcp_read"},
				"send_file": {Owner: "TcpStream", Name: "send_file", Params: []*Type{tFile}, ReturnType: TypeInt, LLVMFunc: "up_tcp_send_file"},
				"fd":        {Owner: "TcpStream", Name: "fd", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_tcp_fd"},
				"close":     {Owner: "TcpStream", Name: "close", Params: nil, ReturnType: TypeNil, LLVMFunc: "up_fd_deinit"},
			},
		},
		"HttpServer": {
			Name:      "HttpServer",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"port":   {Owner: "HttpServer", Name: "port", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_http_port"},
				"accept": {Owner: "HttpServer", Name: "accept", Params: nil, ReturnType: tHttpRequest, LLVMFunc: "up_http_accept"},
				"close":  {Owner: "HttpServer", Name: "close", Params: nil, ReturnType: TypeNil, LLVMFunc: "up_fd_deinit"},
			},
		},
		"HttpRequest": {
			Name:      "HttpRequest",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"method":    {Owner: "HttpRequest", Name: "method", Params: nil, ReturnType: TypeString, LLVMFunc: "up_http_req_method"},
				"path":      {Owner: "HttpRequest", Name: "path", Params: nil, ReturnType: TypeString, LLVMFunc: "up_http_req_path"},
				"body":      {Owner: "HttpRequest", Name: "body", Params: nil, ReturnType: TypeString, LLVMFunc: "up_http_req_body"},
				"status":    {Owner: "HttpRequest", Name: "status", Params: []*Type{TypeInt}, ReturnType: tHttpRequest, LLVMFunc: "up_http_req_status"},
				"header":    {Owner: "HttpRequest", Name: "header", Params: []*Type{TypeString, TypeString}, ReturnType: tHttpRequest, LLVMFunc: "up_http_req_header"},
				"send":      {Owner: "HttpRequest", Name: "send", Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_http_req_send"},
				"send_file": {Owner: "HttpRequest", Name: "send_file", Params: []*Type{tFile}, ReturnType: TypeInt, LLVMFunc: "up_http_req_send_file"},
			},
		},
		"HttpResponse": {
			Name:      "HttpResponse",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"status": {Owner: "HttpResponse", Name: "status", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_http_res_status"},
				"body":   {Owner: "HttpResponse", Name: "body", Params: nil, ReturnType: TypeString, LLVMFunc: "up_http_res_body"},
			},
		},
		"Pipe": {
			Name:        "Pipe",
			IsSyncShare: true,
			CtorParams:  []*Type{TypeInt},
			CtorLLVM:    "up_chan_new",
			StaticMap:   map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"send":      {Owner: "Pipe", Name: "send", Params: []*Type{TypeInt}, ReturnType: tPipe, LLVMFunc: "up_chan_send"},
				"recv":      {Owner: "Pipe", Name: "recv", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_chan_recv"},
				"close":     {Owner: "Pipe", Name: "close", Params: nil, ReturnType: tPipe, LLVMFunc: "up_chan_close"},
				"is_closed": {Owner: "Pipe", Name: "is_closed", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_chan_is_closed"},
			},
		},
		"TypeInfo": {
			Name:      "TypeInfo",
			IsMetaPtr: true,
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"name":         {Owner: "TypeInfo", Name: "name", Params: nil, ReturnType: TypeString, LLVMFunc: "up_typeinfo_name"},
				"kind":         {Owner: "TypeInfo", Name: "kind", Params: nil, ReturnType: TypeString, LLVMFunc: "up_typeinfo_kind"},
				"size":         {Owner: "TypeInfo", Name: "size", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_typeinfo_size"},
				"type_id":      {Owner: "TypeInfo", Name: "type_id", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_typeinfo_id"},
				"field_count":  {Owner: "TypeInfo", Name: "field_count", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_typeinfo_field_count"},
				"field_name":   {Owner: "TypeInfo", Name: "field_name", Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_typeinfo_field_name"},
				"field_type":   {Owner: "TypeInfo", Name: "field_type", Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_typeinfo_field_type"},
				"has_field":    {Owner: "TypeInfo", Name: "has_field", Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_typeinfo_has_field"},
				"method_count": {Owner: "TypeInfo", Name: "method_count", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_typeinfo_method_count"},
				"method_name":  {Owner: "TypeInfo", Name: "method_name", Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_typeinfo_method_name"},
				"has_method":   {Owner: "TypeInfo", Name: "has_method", Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_typeinfo_has_method"},
			},
		},
		"CancelToken": {
			Name:        "CancelToken",
			IsSyncShare: true,
			CtorParams:  []*Type{},
			CtorLLVM:    "up_cancel_new",
			StaticMap:   map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"cancel":          {Owner: "CancelToken", Name: "cancel", Params: nil, ReturnType: tCancelToken, LLVMFunc: "up_cancel_trigger"},
				"is_cancelled":    {Owner: "CancelToken", Name: "is_cancelled", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_cancel_is_cancelled"},
				"cancel_after_ms": {Owner: "CancelToken", Name: "cancel_after_ms", Params: []*Type{TypeInt}, ReturnType: tCancelToken, LLVMFunc: "up_cancel_after_ms"},
			},
		},
		"FlowGroup": {
			Name:       "FlowGroup",
			CtorParams: []*Type{},
			CtorLLVM:   "up_fgroup_new",
			StaticMap:  map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"wait_all":   {Owner: "FlowGroup", Name: "wait_all", Params: nil, ReturnType: tFlowGroup, LLVMFunc: "up_fgroup_wait_all"},
				"wait_any":   {Owner: "FlowGroup", Name: "wait_any", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_fgroup_wait_any"},
				"cancel":     {Owner: "FlowGroup", Name: "cancel", Params: nil, ReturnType: tFlowGroup, LLVMFunc: "up_fgroup_cancel"},
				"token":      {Owner: "FlowGroup", Name: "token", Params: nil, ReturnType: tCancelToken, LLVMFunc: "up_fgroup_token"},
				"pipe":       {Owner: "FlowGroup", Name: "pipe", Params: []*Type{TypeInt}, ReturnType: tPipe, LLVMFunc: "up_fgroup_chan"},
				"count":      {Owner: "FlowGroup", Name: "count", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_fgroup_count"},
				"done_count": {Owner: "FlowGroup", Name: "done_count", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_fgroup_done_count"},
			},
		},
		"StrBuf": {
			Name:       "StrBuf",
			CtorParams: []*Type{},
			CtorLLVM:   "up_strbuf_new",
			StaticMap:  map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"append":      {Owner: "StrBuf", Name: "append", Params: []*Type{TypeString}, ReturnType: tStrBuf, LLVMFunc: "up_strbuf_append"},
				"append_line": {Owner: "StrBuf", Name: "append_line", Params: []*Type{TypeString}, ReturnType: tStrBuf, LLVMFunc: "up_strbuf_append_line"},
				"appendLine":  {Owner: "StrBuf", Name: "append_line", Params: []*Type{TypeString}, ReturnType: tStrBuf, LLVMFunc: "up_strbuf_append_line"},
				"append_int":  {Owner: "StrBuf", Name: "append_int", Params: []*Type{TypeInt}, ReturnType: tStrBuf, LLVMFunc: "up_strbuf_append_int"},
				"appendInt":   {Owner: "StrBuf", Name: "append_int", Params: []*Type{TypeInt}, ReturnType: tStrBuf, LLVMFunc: "up_strbuf_append_int"},
				"append_byte": {Owner: "StrBuf", Name: "append_byte", Params: []*Type{TypeByte}, ReturnType: tStrBuf, LLVMFunc: "up_strbuf_append_byte"},
				"appendByte":  {Owner: "StrBuf", Name: "append_byte", Params: []*Type{TypeByte}, ReturnType: tStrBuf, LLVMFunc: "up_strbuf_append_byte"},
				"len":         {Owner: "StrBuf", Name: "len", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_strbuf_len"},
				"clear":       {Owner: "StrBuf", Name: "clear", Params: nil, ReturnType: tStrBuf, LLVMFunc: "up_strbuf_clear"},
				"str":         {Owner: "StrBuf", Name: "str", Params: nil, ReturnType: TypeString, LLVMFunc: "up_strbuf_str"},
			},
		},
		"RwLock": {
			Name:        "RwLock",
			IsSyncShare: true,
			CtorParams:  []*Type{},
			CtorLLVM:    "up_rwlock_new",
			StaticMap:   map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"read_lock":  {Owner: "RwLock", Name: "read_lock", Params: nil, ReturnType: tRwLock, LLVMFunc: "up_rwlock_rdlock"},
				"write_lock": {Owner: "RwLock", Name: "write_lock", Params: nil, ReturnType: tRwLock, LLVMFunc: "up_rwlock_wrlock"},
				"unlock":     {Owner: "RwLock", Name: "unlock", Params: nil, ReturnType: tRwLock, LLVMFunc: "up_rwlock_unlock"},
			},
		},
		"UdpSocket": {
			Name:      "UdpSocket",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"fd":        {Owner: "UdpSocket", Name: "fd", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sock_fd"},
				"port":      {Owner: "UdpSocket", Name: "port", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sock_port"},
				"send_to":   {Owner: "UdpSocket", Name: "send_to", Params: []*Type{TypeString, TypeInt, TypeString}, ReturnType: TypeInt, LLVMFunc: "up_sock_send_to"},
				"recv":      {Owner: "UdpSocket", Name: "recv", Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_sock_recv_from"},
				"recv_from": {Owner: "UdpSocket", Name: "recv_from", Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_sock_recv_from"},
				"close":     {Owner: "UdpSocket", Name: "close", Params: nil, ReturnType: TypeNil, LLVMFunc: "up_sock_deinit"},
			},
		},
		"Socket": {
			Name:      "Socket",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"fd":        {Owner: "Socket", Name: "fd", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sock_fd"},
				"port":      {Owner: "Socket", Name: "port", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sock_port"},
				"send_to":   {Owner: "Socket", Name: "send_to", Params: []*Type{TypeString, TypeInt, TypeString}, ReturnType: TypeInt, LLVMFunc: "up_sock_send_to"},
				"recv":      {Owner: "Socket", Name: "recv", Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_sock_recv_from"},
				"recv_from": {Owner: "Socket", Name: "recv_from", Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_sock_recv_from"},
				"close":     {Owner: "Socket", Name: "close", Params: nil, ReturnType: TypeNil, LLVMFunc: "up_sock_deinit"},
			},
		},
		"Error": {
			Name:       "Error",
			CtorParams: []*Type{TypeInt, TypeString},
			CtorLLVM:   "up_err_new",
			StaticMap:  map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"code":    {Owner: "Error", Name: "code", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_err_code"},
				"message": {Owner: "Error", Name: "message", Params: nil, ReturnType: TypeString, LLVMFunc: "up_err_msg"},
				"is_ok":   {Owner: "Error", Name: "is_ok", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_err_is_ok"},
				"isOk":    {Owner: "Error", Name: "is_ok", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_err_is_ok"},
				"is_err":  {Owner: "Error", Name: "is_err", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_err_is_err"},
				"isErr":   {Owner: "Error", Name: "is_err", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_err_is_err"},
				"wrap":    {Owner: "Error", Name: "wrap", Params: []*Type{TypeString}, ReturnType: ClassOf("Error"), LLVMFunc: "up_err_wrap"},
			},
		},
		"Bytes": {
			Name:       "Bytes",
			CtorParams: []*Type{TypeInt},
			CtorLLVM:   "up_bytes_alloc",
			StaticMap:  map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"len":          {Owner: "Bytes", Name: "len", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_bytes_len"},
				"get":          {Owner: "Bytes", Name: "get", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bytes_get"},
				"set":          {Owner: "Bytes", Name: "set", Params: []*Type{TypeInt, TypeInt}, ReturnType: tBytes, LLVMFunc: "up_bytes_set"},
				"read_u16_le":  {Owner: "Bytes", Name: "read_u16_le", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bytes_read_u16_le"},
				"write_u16_le": {Owner: "Bytes", Name: "write_u16_le", Params: []*Type{TypeInt, TypeInt}, ReturnType: tBytes, LLVMFunc: "up_bytes_write_u16_le"},
				"read_i16_le":  {Owner: "Bytes", Name: "read_i16_le", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bytes_read_i16_le"},
				"write_i16_le": {Owner: "Bytes", Name: "write_i16_le", Params: []*Type{TypeInt, TypeInt}, ReturnType: tBytes, LLVMFunc: "up_bytes_write_i16_le"},
				"read_u32_le":  {Owner: "Bytes", Name: "read_u32_le", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bytes_read_u32_le"},
				"write_u32_le": {Owner: "Bytes", Name: "write_u32_le", Params: []*Type{TypeInt, TypeInt}, ReturnType: tBytes, LLVMFunc: "up_bytes_write_u32_le"},
				"read_u32_be":  {Owner: "Bytes", Name: "read_u32_be", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bytes_read_u32_be"},
				"write_u32_be": {Owner: "Bytes", Name: "write_u32_be", Params: []*Type{TypeInt, TypeInt}, ReturnType: tBytes, LLVMFunc: "up_bytes_write_u32_be"},
				"slice":        {Owner: "Bytes", Name: "slice", Params: []*Type{TypeInt, TypeInt}, ReturnType: tBytes, LLVMFunc: "up_bytes_slice"},
				"copy_from":    {Owner: "Bytes", Name: "copy_from", Params: []*Type{TypeInt, tBytes, TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bytes_copy_from"},
				"xor":          {Owner: "Bytes", Name: "xor", Params: []*Type{tBytes}, ReturnType: tBytes, LLVMFunc: "up_bytes_xor"},
				"to_str":       {Owner: "Bytes", Name: "to_str", Params: nil, ReturnType: TypeString, LLVMFunc: "up_bytes_to_str"},
				"to_hex":       {Owner: "Bytes", Name: "to_hex", Params: nil, ReturnType: TypeString, LLVMFunc: "up_bytes_to_hex"},
			},
		},
		"Scheduler": {
			Name:      "Scheduler",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"watch_read":  {Owner: "Scheduler", Name: "watch_read", Params: []*Type{TypeInt, TypeInt}, ReturnType: tScheduler, LLVMFunc: "up_sched_watch_read"},
				"watch_write": {Owner: "Scheduler", Name: "watch_write", Params: []*Type{TypeInt, TypeInt}, ReturnType: tScheduler, LLVMFunc: "up_sched_watch_write"},
				"unwatch":     {Owner: "Scheduler", Name: "unwatch", Params: []*Type{TypeInt}, ReturnType: tScheduler, LLVMFunc: "up_sched_unwatch"},
				"poll":        {Owner: "Scheduler", Name: "poll", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_sched_poll"},
				"ready_tag":   {Owner: "Scheduler", Name: "ready_tag", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_sched_ready_tag"},
				"close":       {Owner: "Scheduler", Name: "close", Params: nil, ReturnType: TypeNil, LLVMFunc: "up_sched_deinit"},
			},
		},
		"FlowPool": {
			Name:       "FlowPool",
			CtorParams: []*Type{TypeInt},
			CtorLLVM:   "up_tpool_new",
			StaticMap:  map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"workers": {Owner: "FlowPool", Name: "workers", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_tpool_workers"},
				"close":   {Owner: "FlowPool", Name: "close", Params: nil, ReturnType: TypeNil, LLVMFunc: "up_tpool_close"},
			},
		},
		"ProcessPool": {
			Name:       "ProcessPool",
			CtorParams: []*Type{TypeInt},
			CtorLLVM:   "up_ppool_new",
			StaticMap:  map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"workers": {Owner: "ProcessPool", Name: "workers", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_ppool_workers"},
				"close":   {Owner: "ProcessPool", Name: "close", Params: nil, ReturnType: TypeNil, LLVMFunc: "up_ppool_close"},
			},
		},
		"Date": {
			Name:      "Date",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"year":         {Owner: "Date", Name: "year", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_date_year"},
				"month":        {Owner: "Date", Name: "month", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_date_month"},
				"day":          {Owner: "Date", Name: "day", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_date_day"},
				"hour":         {Owner: "Date", Name: "hour", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_date_hour"},
				"minute":       {Owner: "Date", Name: "minute", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_date_minute"},
				"second":       {Owner: "Date", Name: "second", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_date_second"},
				"weekday":      {Owner: "Date", Name: "weekday", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_date_weekday"},
				"unix":         {Owner: "Date", Name: "unix", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_date_unix"},
				"iso":          {Owner: "Date", Name: "iso", Params: nil, ReturnType: TypeString, LLVMFunc: "up_date_iso"},
				"format_date":  {Owner: "Date", Name: "format_date", Params: nil, ReturnType: TypeString, LLVMFunc: "up_date_format_date"},
				"format_time":  {Owner: "Date", Name: "format_time", Params: nil, ReturnType: TypeString, LLVMFunc: "up_date_format_time"},
				"add_days":     {Owner: "Date", Name: "add_days", Params: []*Type{TypeInt}, ReturnType: tDate, LLVMFunc: "up_date_add_days"},
				"add_seconds":  {Owner: "Date", Name: "add_seconds", Params: []*Type{TypeInt}, ReturnType: tDate, LLVMFunc: "up_date_add_seconds"},
				"diff_seconds": {Owner: "Date", Name: "diff_seconds", Params: []*Type{tDate}, ReturnType: TypeInt, LLVMFunc: "up_date_diff_seconds"},
			},
		},
		"DynLib": {
			Name:      "DynLib",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"is_valid":   {Owner: "DynLib", Name: "is_valid", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_dynlib_is_valid"},
				"sym":        {Owner: "DynLib", Name: "sym", Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_dynlib_sym"},
				"call0":      {Owner: "DynLib", Name: "call0", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_dynlib_call0"},
				"call1":      {Owner: "DynLib", Name: "call1", Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_dynlib_call1"},
				"call2":      {Owner: "DynLib", Name: "call2", Params: []*Type{TypeInt, TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_dynlib_call2"},
				"call3":      {Owner: "DynLib", Name: "call3", Params: []*Type{TypeInt, TypeInt, TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_dynlib_call3"},
				"call_str1":  {Owner: "DynLib", Name: "call_str1", Params: []*Type{TypeInt, TypeString}, ReturnType: TypeInt, LLVMFunc: "up_dynlib_call_str1"},
				"call_f64_1": {Owner: "DynLib", Name: "call_f64_1", Params: []*Type{TypeInt, TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_dynlib_call_f64_1"},
			},
		},
		"Json": {
			Name:      "Json",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"is_valid":  {Owner: "Json", Name: "is_valid", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_json_is_valid"},
				"kind":      {Owner: "Json", Name: "kind", Params: nil, ReturnType: TypeString, LLVMFunc: "up_json_kind"},
				"get":       {Owner: "Json", Name: "get", Params: []*Type{TypeString}, ReturnType: tJson, LLVMFunc: "up_json_get"},
				"at":        {Owner: "Json", Name: "at", Params: []*Type{TypeInt}, ReturnType: tJson, LLVMFunc: "up_json_at"},
				"has":       {Owner: "Json", Name: "has", Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_json_has"},
				"len":       {Owner: "Json", Name: "len", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_json_len"},
				"as_str":    {Owner: "Json", Name: "as_str", Params: nil, ReturnType: TypeString, LLVMFunc: "up_json_as_str"},
				"as_int":    {Owner: "Json", Name: "as_int", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_json_as_int"},
				"as_float":  {Owner: "Json", Name: "as_float", Params: nil, ReturnType: TypeFloat, LLVMFunc: "up_json_as_float"},
				"as_bool":   {Owner: "Json", Name: "as_bool", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_json_as_bool"},
				"is_null":   {Owner: "Json", Name: "is_null", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_json_is_null"},
				"set_str":   {Owner: "Json", Name: "set_str", Params: []*Type{TypeString, TypeString}, ReturnType: tJson, LLVMFunc: "up_json_set_str"},
				"set_int":   {Owner: "Json", Name: "set_int", Params: []*Type{TypeString, TypeInt}, ReturnType: tJson, LLVMFunc: "up_json_set_int"},
				"set_float": {Owner: "Json", Name: "set_float", Params: []*Type{TypeString, TypeFloat}, ReturnType: tJson, LLVMFunc: "up_json_set_float"},
				"set_bool":  {Owner: "Json", Name: "set_bool", Params: []*Type{TypeString, TypeBool}, ReturnType: tJson, LLVMFunc: "up_json_set_bool"},
				"set":       {Owner: "Json", Name: "set", Params: []*Type{TypeString, tJson}, ReturnType: tJson, LLVMFunc: "up_json_set"},
				"push_str":  {Owner: "Json", Name: "push_str", Params: []*Type{TypeString}, ReturnType: tJson, LLVMFunc: "up_json_push_str"},
				"push_int":  {Owner: "Json", Name: "push_int", Params: []*Type{TypeInt}, ReturnType: tJson, LLVMFunc: "up_json_push_int"},
				"push":      {Owner: "Json", Name: "push", Params: []*Type{tJson}, ReturnType: tJson, LLVMFunc: "up_json_push"},
				"keys":      {Owner: "Json", Name: "keys", Params: nil, ReturnType: tStrList, LLVMFunc: "up_json_keys"},
				"stringify": {Owner: "Json", Name: "stringify", Params: nil, ReturnType: TypeString, LLVMFunc: "up_json_stringify"},
			},
		},
		"Regex": {
			Name:      "Regex",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"is_valid":    {Owner: "Regex", Name: "is_valid", Params: nil, ReturnType: TypeBool, LLVMFunc: "up_regex_is_valid"},
				"is_match":    {Owner: "Regex", Name: "is_match", Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_regex_is_match"},
				"find":        {Owner: "Regex", Name: "find", Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_regex_find"},
				"find_index":  {Owner: "Regex", Name: "find_index", Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_regex_find_index"},
				"count":       {Owner: "Regex", Name: "count", Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_regex_count"},
				"replace_all": {Owner: "Regex", Name: "replace_all", Params: []*Type{TypeString, TypeString}, ReturnType: TypeString, LLVMFunc: "up_regex_replace_all"},
			},
		},
		"SharedMem": {
			Name:      "SharedMem",
			StaticMap: map[string]*BuiltinSysMethod{},
			MethodMap: map[string]*BuiltinSysMethod{
				"size":       {Owner: "SharedMem", Name: "size", Params: nil, ReturnType: TypeInt, LLVMFunc: "up_shm_size"},
				"write_str":  {Owner: "SharedMem", Name: "write_str", Params: []*Type{TypeInt, TypeString}, ReturnType: TypeInt, LLVMFunc: "up_shm_write_str"},
				"read_str":   {Owner: "SharedMem", Name: "read_str", Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_shm_read_str"},
				"write_int":  {Owner: "SharedMem", Name: "write_int", Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_shm_write_int"},
				"read_int":   {Owner: "SharedMem", Name: "read_int", Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_shm_read_int"},
				"atomic_add": {Owner: "SharedMem", Name: "atomic_add", Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_shm_atomic_add"},
				"close":      {Owner: "SharedMem", Name: "close", Params: nil, ReturnType: TypeNil, LLVMFunc: "up_shm_close"},
			},
		},
	}
	initStdlibModules()
}

func IsBuiltinSysClass(name string) bool {
	_, ok := BuiltinSysClasses[name]
	return ok
}

func (t *Type) IsSyncSharedHandle() bool {
	if t == nil {
		return false
	}
	if cls, ok := BuiltinSysClasses[t.BaseClassName()]; ok {
		return cls.IsSyncShare
	}
	return false
}

func (t *Type) IsSimdValue() bool {
	return t != nil && t.Kind == KindClass && t.Name == "Simd"
}

func (t *Type) IsMetaPtr() bool {
	if t == nil {
		return false
	}
	if cls, ok := BuiltinSysClasses[t.BaseClassName()]; ok {
		return cls.IsMetaPtr
	}
	return false
}

func (c *Checker) checkSysStaticCall(call *ast.CallExpr, clsName, methodName string, argTypes []*Type) (*Type, bool) {
	sc, ok := BuiltinSysClasses[clsName]
	if !ok {
		return nil, false
	}
	m, ok := sc.StaticMap[methodName]
	if !ok {
		c.errorf(call.Pos, "built-in class %s has no static method %s", clsName, methodName)
		return TypeInvalid, true
	}
	c.verifySysArgs(call.Pos, clsName+"."+methodName, m.Params, argTypes)
	c.setCallTarget(call, &CallTarget{Kind: CallSysStatic, SysMethod: m})
	return m.ReturnType, true
}

func (c *Checker) checkSysMethodCall(call *ast.CallExpr, clsName, methodName string, argTypes []*Type) (*Type, bool) {
	sc, ok := BuiltinSysClasses[clsName]
	if !ok {
		return nil, false
	}
	m, ok := sc.MethodMap[methodName]
	if !ok {
		c.errorf(call.Pos, "built-in class %s has no method %s", clsName, methodName)
		return TypeInvalid, true
	}
	c.verifySysArgs(call.Pos, clsName+"."+methodName, m.Params, argTypes)
	c.setCallTarget(call, &CallTarget{Kind: CallSysMethod, SysMethod: m})
	return m.ReturnType, true
}

func (c *Checker) checkSysCtorCall(call *ast.CallExpr, clsName string, argTypes []*Type) (*Type, bool) {
	sc, ok := BuiltinSysClasses[clsName]
	if !ok {
		return nil, false
	}
	if sc.CtorLLVM == "" {
		c.errorf(call.Pos, "built-in class %s cannot be constructed directly; use its static factory methods", clsName)
		return TypeInvalid, true
	}
	if clsName == "Error" && len(argTypes) == 1 && IsAssignable(TypeString, argTypes[0]) {
		c.setCallTarget(call, &CallTarget{Kind: CallSysCtor, SysClass: sc})
		return ClassOf(clsName), true
	}
	c.verifySysArgs(call.Pos, clsName, sc.CtorParams, argTypes)
	c.setCallTarget(call, &CallTarget{Kind: CallSysCtor, SysClass: sc})
	return ClassOf(clsName), true
}

func (c *Checker) verifySysArgs(pos token.Pos, name string, expected, got []*Type) {
	if len(got) != len(expected) {
		c.errorf(pos, "%s expects %d argument(s), got %d", name, len(expected), len(got))
		return
	}
	for i, exp := range expected {
		if !IsAssignable(exp, got[i]) {
			c.errorf(pos, "argument %d of %s expects %s, got %s", i+1, name, exp, got[i])
		}
	}
}
