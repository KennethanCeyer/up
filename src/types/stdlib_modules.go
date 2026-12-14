package types

// StdModule represents a built-in lowercase standard library package (e.g. `import file`, `import path`, `import asyncio`).
type StdModule struct {
	Name      string
	Functions map[string]*BuiltinSysMethod
}

var BuiltinStdModules map[string]*StdModule

func initStdlibModules() {
	tFile := ClassOf("File")
	tTcpListener := ClassOf("TcpListener")
	tTcpStream := ClassOf("TcpStream")
	tHttpServer := ClassOf("HttpServer")
	tHttpResponse := ClassOf("HttpResponse")
	tUdpSocket := ClassOf("UdpSocket")
	tError := ClassOf("Error")
	tDate := ClassOf("Date")
	tDynLib := ClassOf("DynLib")
	tJson := ClassOf("Json")
	tRegex := ClassOf("Regex")
	tBytes := ClassOf("Bytes")
	tScheduler := ClassOf("Scheduler")
	tStrList := ListOf(TypeString)
	tFloatList := ListOf(TypeFloat)

	BuiltinStdModules = map[string]*StdModule{
		"file": {
			Name: "file",
			Functions: map[string]*BuiltinSysMethod{
				"open":      {Owner: "file", Name: "open", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: tFile, LLVMFunc: "up_file_open"},
				"read_all":  {Owner: "file", Name: "read_all", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_file_read_all"},
				"readAll":   {Owner: "file", Name: "read_all", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_file_read_all"},
				"write_all": {Owner: "file", Name: "write_all", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeInt, LLVMFunc: "up_file_write_all"},
				"writeAll":       {Owner: "file", Name: "write_all", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeInt, LLVMFunc: "up_file_write_all"},
				"write_byte_list": {Owner: "file", Name: "write_byte_list", IsStatic: true, Params: []*Type{TypeString, ListOf(TypeInt)}, ReturnType: TypeInt, LLVMFunc: "up_file_write_byte_list"},
				"writeByteList":  {Owner: "file", Name: "write_byte_list", IsStatic: true, Params: []*Type{TypeString, ListOf(TypeInt)}, ReturnType: TypeInt, LLVMFunc: "up_file_write_byte_list"},
				"remove":    {Owner: "file", Name: "remove", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_file_remove"},
				"exists":    {Owner: "file", Name: "exists", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_fs_exists"},
				"mkdir":     {Owner: "file", Name: "mkdir", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_fs_mkdir"},
				"mkdir_all": {Owner: "file", Name: "mkdir_all", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_fs_mkdir_all"},
				"mkdirAll":  {Owner: "file", Name: "mkdir_all", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_fs_mkdir_all"},
				"is_dir":    {Owner: "file", Name: "is_dir", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_fs_is_dir"},
				"isDir":     {Owner: "file", Name: "is_dir", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_fs_is_dir"},
				"list_dir":  {Owner: "file", Name: "list_dir", IsStatic: true, Params: []*Type{TypeString}, ReturnType: tStrList, LLVMFunc: "up_fs_list_dir"},
				"listDir":   {Owner: "file", Name: "list_dir", IsStatic: true, Params: []*Type{TypeString}, ReturnType: tStrList, LLVMFunc: "up_fs_list_dir"},
				"temp_dir":  {Owner: "file", Name: "temp_dir", IsStatic: true, Params: nil, ReturnType: TypeString, LLVMFunc: "up_fs_temp_dir"},
				"tempDir":   {Owner: "file", Name: "temp_dir", IsStatic: true, Params: nil, ReturnType: TypeString, LLVMFunc: "up_fs_temp_dir"},
				"rename":    {Owner: "file", Name: "rename", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeBool, LLVMFunc: "up_fs_rename"},
			},
		},
		"path": {
			Name: "path",
			Functions: map[string]*BuiltinSysMethod{
				"join":   {Owner: "path", Name: "join", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeString, LLVMFunc: "up_path_join"},
				"base":   {Owner: "path", Name: "base", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_path_base"},
				"dir":    {Owner: "path", Name: "dir", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_path_dir"},
				"ext":    {Owner: "path", Name: "ext", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_path_ext"},
				"is_abs": {Owner: "path", Name: "is_abs", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_path_is_abs"},
			},
		},
		"math": {
			Name: "math",
			Functions: map[string]*BuiltinSysMethod{
				"pi":    {Owner: "math", Name: "pi", IsStatic: true, Params: nil, ReturnType: TypeFloat, LLVMFunc: "up_math_pi"},
				"e":     {Owner: "math", Name: "e", IsStatic: true, Params: nil, ReturnType: TypeFloat, LLVMFunc: "up_math_e"},
				"sin":   {Owner: "math", Name: "sin", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_sin"},
				"cos":   {Owner: "math", Name: "cos", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_cos"},
				"tan":   {Owner: "math", Name: "tan", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_tan"},
				"asin":  {Owner: "math", Name: "asin", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_asin"},
				"acos":  {Owner: "math", Name: "acos", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_acos"},
				"atan":  {Owner: "math", Name: "atan", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_atan"},
				"atan2": {Owner: "math", Name: "atan2", IsStatic: true, Params: []*Type{TypeFloat, TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_atan2"},
				"exp":   {Owner: "math", Name: "exp", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_exp"},
				"log":   {Owner: "math", Name: "log", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_log"},
				"log2":  {Owner: "math", Name: "log2", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_log2"},
				"log10": {Owner: "math", Name: "log10", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_log10"},
				"pow":   {Owner: "math", Name: "pow", IsStatic: true, Params: []*Type{TypeFloat, TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_pow"},
				"sqrt":  {Owner: "math", Name: "sqrt", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_sqrt"},
				"floor": {Owner: "math", Name: "floor", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_floor"},
				"ceil":  {Owner: "math", Name: "ceil", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_ceil"},
				"round": {Owner: "math", Name: "round", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_round"},
				"clamp": {Owner: "math", Name: "clamp", IsStatic: true, Params: []*Type{TypeFloat, TypeFloat, TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_math_clamp"},
			},
		},
		"strings": {
			Name: "strings",
			Functions: map[string]*BuiltinSysMethod{
				"join":      {Owner: "strings", Name: "join", IsStatic: true, Params: []*Type{tStrList, TypeString}, ReturnType: TypeString, LLVMFunc: "up_strings_join"},
				"repeat":    {Owner: "strings", Name: "repeat", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_strings_repeat"},
				"pad_left":  {Owner: "strings", Name: "pad_left", IsStatic: true, Params: []*Type{TypeString, TypeInt, TypeString}, ReturnType: TypeString, LLVMFunc: "up_strings_pad_left"},
				"pad_right": {Owner: "strings", Name: "pad_right", IsStatic: true, Params: []*Type{TypeString, TypeInt, TypeString}, ReturnType: TypeString, LLVMFunc: "up_strings_pad_right"},
			},
		},
		"os": {
			Name: "os",
			Functions: map[string]*BuiltinSysMethod{
				"pid":       {Owner: "os", Name: "pid", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_os_pid"},
				"ppid":      {Owner: "os", Name: "ppid", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_os_ppid"},
				"hostname":  {Owner: "os", Name: "hostname", IsStatic: true, Params: nil, ReturnType: TypeString, LLVMFunc: "up_os_hostname"},
				"platform":  {Owner: "os", Name: "platform", IsStatic: true, Params: nil, ReturnType: TypeString, LLVMFunc: "up_os_platform"},
				"cpu_count": {Owner: "os", Name: "cpu_count", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_thread_cpus"},
				"sleep_ms":  {Owner: "os", Name: "sleep_ms", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_thread_sleep_ms"},
				"time_ms":   {Owner: "os", Name: "time_ms", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_clock_ms"},
				"env":       {Owner: "os", Name: "env", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_env_get"},
				"has_env":   {Owner: "os", Name: "has_env", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_env_has"},
				"set_env":   {Owner: "os", Name: "set_env", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeBool, LLVMFunc: "up_env_set"},
				"args":      {Owner: "os", Name: "args", IsStatic: true, Params: nil, ReturnType: tStrList, LLVMFunc: "up_env_args"},
				"cwd":       {Owner: "os", Name: "cwd", IsStatic: true, Params: nil, ReturnType: TypeString, LLVMFunc: "up_env_cwd"},
				"exit":      {Owner: "os", Name: "exit", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_env_exit"},
			},
		},
		"env": {
			Name: "env",
			Functions: map[string]*BuiltinSysMethod{
				"get":  {Owner: "env", Name: "get", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_env_get"},
				"has":  {Owner: "env", Name: "has", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_env_has"},
				"set":  {Owner: "env", Name: "set", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeBool, LLVMFunc: "up_env_set"},
				"args": {Owner: "env", Name: "args", IsStatic: true, Params: nil, ReturnType: tStrList, LLVMFunc: "up_env_args"},
				"cwd":  {Owner: "env", Name: "cwd", IsStatic: true, Params: nil, ReturnType: TypeString, LLVMFunc: "up_env_cwd"},
				"exit": {Owner: "env", Name: "exit", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_env_exit"},
			},
		},
		"process": {
			Name: "process",
			Functions: map[string]*BuiltinSysMethod{
				"exec":    {Owner: "process", Name: "exec", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_proc_exec"},
				"capture": {Owner: "process", Name: "capture", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_proc_capture"},
			},
		},
		"io": {
			Name: "io",
			Functions: map[string]*BuiltinSysMethod{
				"print":          {Owner: "io", Name: "print", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeNil, LLVMFunc: "up_io_print"},
				"println":        {Owner: "io", Name: "println", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeNil, LLVMFunc: "up_io_println"},
				"eprint":         {Owner: "io", Name: "eprint", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeNil, LLVMFunc: "up_io_eprint"},
				"eprintln":       {Owner: "io", Name: "eprintln", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeNil, LLVMFunc: "up_io_eprintln"},
				"flush":          {Owner: "io", Name: "flush", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_io_flush"},
				"read_line":      {Owner: "io", Name: "read_line", IsStatic: true, Params: nil, ReturnType: TypeString, LLVMFunc: "up_io_read_line"},
				"input":          {Owner: "io", Name: "input", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_io_input"},
				"read_all":        {Owner: "io", Name: "read_all", IsStatic: true, Params: nil, ReturnType: TypeString, LLVMFunc: "up_io_read_all"},
				"read_byte":       {Owner: "io", Name: "read_byte", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_io_read_byte"},
				"read_int":        {Owner: "io", Name: "read_int", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_io_read_int"},
				"read_float":      {Owner: "io", Name: "read_float", IsStatic: true, Params: nil, ReturnType: TypeFloat, LLVMFunc: "up_io_read_float"},
				"cursor_move":    {Owner: "io", Name: "cursor_move", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_io_cursor_move"},
				"cursor_up":      {Owner: "io", Name: "cursor_up", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_io_cursor_up"},
				"cursor_down":    {Owner: "io", Name: "cursor_down", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_io_cursor_down"},
				"cursor_left":    {Owner: "io", Name: "cursor_left", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_io_cursor_left"},
				"cursor_right":   {Owner: "io", Name: "cursor_right", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_io_cursor_right"},
				"cursor_save":    {Owner: "io", Name: "cursor_save", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_io_cursor_save"},
				"cursor_restore": {Owner: "io", Name: "cursor_restore", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_io_cursor_restore"},
				"cursor_hide":    {Owner: "io", Name: "cursor_hide", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_io_cursor_hide"},
				"cursor_show":    {Owner: "io", Name: "cursor_show", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_io_cursor_show"},
				"clear":          {Owner: "io", Name: "clear", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_io_clear"},
				"clear_line":     {Owner: "io", Name: "clear_line", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_io_clear_line"},
				"is_tty":          {Owner: "io", Name: "is_tty", IsStatic: true, Params: nil, ReturnType: TypeBool, LLVMFunc: "up_io_is_tty"},
				"term_width":      {Owner: "io", Name: "term_width", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_io_term_width"},
				"term_height":     {Owner: "io", Name: "term_height", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_io_term_height"},
				"set_raw_mode":    {Owner: "io", Name: "set_raw_mode", IsStatic: true, Params: []*Type{TypeBool}, ReturnType: TypeBool, LLVMFunc: "up_io_set_raw_mode"},
				"read_key":        {Owner: "io", Name: "read_key", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_io_read_key"},
				"stdin_available": {Owner: "io", Name: "stdin_available", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_io_stdin_available"},
				"set_input_buf":   {Owner: "io", Name: "set_input_buf", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_io_set_input_buf"},
				"read_buffered":   {Owner: "io", Name: "read_buffered", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_io_read_buffered"},
				"unread_byte":     {Owner: "io", Name: "unread_byte", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_io_unread_byte"},
				"flush_stdin":     {Owner: "io", Name: "flush_stdin", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_io_flush_stdin"},
				"color":           {Owner: "io", Name: "color", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_io_color"},
				"bg_color":        {Owner: "io", Name: "bg_color", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_io_bg_color"},
				"style_reset":     {Owner: "io", Name: "style_reset", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_io_style_reset"},
			},
		},
		"term": {
			Name: "term",
			Functions: map[string]*BuiltinSysMethod{
				"is_tty":             {Owner: "term", Name: "is_tty", IsStatic: true, Params: nil, ReturnType: TypeBool, LLVMFunc: "up_term_is_tty"},
				"isTty":              {Owner: "term", Name: "is_tty", IsStatic: true, Params: nil, ReturnType: TypeBool, LLVMFunc: "up_term_is_tty"},
				"is_stdin_tty":       {Owner: "term", Name: "is_stdin_tty", IsStatic: true, Params: nil, ReturnType: TypeBool, LLVMFunc: "up_term_is_stdin_tty"},
				"isStdinTty":         {Owner: "term", Name: "is_stdin_tty", IsStatic: true, Params: nil, ReturnType: TypeBool, LLVMFunc: "up_term_is_stdin_tty"},
				"width":              {Owner: "term", Name: "width", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_term_width"},
				"height":             {Owner: "term", Name: "height", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_term_height"},
				"set_color":          {Owner: "term", Name: "set_color", IsStatic: true, Params: []*Type{TypeBool}, ReturnType: TypeNil, LLVMFunc: "up_term_set_color"},
				"setColor":           {Owner: "term", Name: "set_color", IsStatic: true, Params: []*Type{TypeBool}, ReturnType: TypeNil, LLVMFunc: "up_term_set_color"},
				"reset_color":        {Owner: "term", Name: "reset_color", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_term_reset_color"},
				"resetColor":         {Owner: "term", Name: "reset_color", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_term_reset_color"},
				"color_enabled":      {Owner: "term", Name: "color_enabled", IsStatic: true, Params: nil, ReturnType: TypeBool, LLVMFunc: "up_term_color_enabled"},
				"colorEnabled":       {Owner: "term", Name: "color_enabled", IsStatic: true, Params: nil, ReturnType: TypeBool, LLVMFunc: "up_term_color_enabled"},
				"supports_truecolor": {Owner: "term", Name: "supports_truecolor", IsStatic: true, Params: nil, ReturnType: TypeBool, LLVMFunc: "up_term_supports_truecolor"},
				"supportsTrueColor":  {Owner: "term", Name: "supports_truecolor", IsStatic: true, Params: nil, ReturnType: TypeBool, LLVMFunc: "up_term_supports_truecolor"},
				"style":              {Owner: "term", Name: "style", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_style"},
				"fg":                 {Owner: "term", Name: "fg", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_fg"},
				"bg":                 {Owner: "term", Name: "bg", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_bg"},
				"rgb":                {Owner: "term", Name: "rgb", IsStatic: true, Params: []*Type{TypeString, TypeInt, TypeInt, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_rgb"},
				"bg_rgb":             {Owner: "term", Name: "bg_rgb", IsStatic: true, Params: []*Type{TypeString, TypeInt, TypeInt, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_bg_rgb"},
				"bgRgb":              {Owner: "term", Name: "bg_rgb", IsStatic: true, Params: []*Type{TypeString, TypeInt, TypeInt, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_bg_rgb"},
				"bold":               {Owner: "term", Name: "bold", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_bold"},
				"dim":                {Owner: "term", Name: "dim", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_dim"},
				"italic":             {Owner: "term", Name: "italic", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_italic"},
				"underline":          {Owner: "term", Name: "underline", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_underline"},
				"inverse":            {Owner: "term", Name: "inverse", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_inverse"},
				"red":                {Owner: "term", Name: "red", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_red"},
				"green":              {Owner: "term", Name: "green", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_green"},
				"yellow":             {Owner: "term", Name: "yellow", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_yellow"},
				"blue":               {Owner: "term", Name: "blue", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_blue"},
				"magenta":            {Owner: "term", Name: "magenta", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_magenta"},
				"cyan":               {Owner: "term", Name: "cyan", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_cyan"},
				"gray":               {Owner: "term", Name: "gray", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_gray"},
				"white":              {Owner: "term", Name: "white", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_white"},
				"strip_ansi":         {Owner: "term", Name: "strip_ansi", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_strip_ansi"},
				"stripAnsi":          {Owner: "term", Name: "strip_ansi", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_strip_ansi"},
				"visible_len":        {Owner: "term", Name: "visible_len", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_term_visible_len"},
				"visibleLen":         {Owner: "term", Name: "visible_len", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_term_visible_len"},
				"hr":                 {Owner: "term", Name: "hr", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_hr"},
				"bar":                {Owner: "term", Name: "bar", IsStatic: true, Params: []*Type{TypeFloat, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_bar"},
				"clear":              {Owner: "term", Name: "clear", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_term_clear"},
				"clear_line":         {Owner: "term", Name: "clear_line", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_term_clear_line"},
				"clearLine":          {Owner: "term", Name: "clear_line", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_term_clear_line"},
				"move_to":            {Owner: "term", Name: "move_to", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_term_move_to"},
				"moveTo":             {Owner: "term", Name: "move_to", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_term_move_to"},
				"hide_cursor":        {Owner: "term", Name: "hide_cursor", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_term_hide_cursor"},
				"hideCursor":         {Owner: "term", Name: "hide_cursor", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_term_hide_cursor"},
				"show_cursor":        {Owner: "term", Name: "show_cursor", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_term_show_cursor"},
				"showCursor":         {Owner: "term", Name: "show_cursor", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_term_show_cursor"},
				"raw_mode":           {Owner: "term", Name: "raw_mode", IsStatic: true, Params: []*Type{TypeBool}, ReturnType: TypeBool, LLVMFunc: "up_term_raw_mode"},
				"rawMode":            {Owner: "term", Name: "raw_mode", IsStatic: true, Params: []*Type{TypeBool}, ReturnType: TypeBool, LLVMFunc: "up_term_raw_mode"},
				"stdin_ready":        {Owner: "term", Name: "stdin_ready", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_term_stdin_ready"},
				"stdinReady":         {Owner: "term", Name: "stdin_ready", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_term_stdin_ready"},
				"read_key":           {Owner: "term", Name: "read_key", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_term_read_key"},
				"readKey":            {Owner: "term", Name: "read_key", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_term_read_key"},
				"history_add":        {Owner: "term", Name: "history_add", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeNil, LLVMFunc: "up_term_history_add"},
				"historyAdd":         {Owner: "term", Name: "history_add", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeNil, LLVMFunc: "up_term_history_add"},
				"history_len":        {Owner: "term", Name: "history_len", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_term_history_len"},
				"historyLen":         {Owner: "term", Name: "history_len", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_term_history_len"},
				"history_get":        {Owner: "term", Name: "history_get", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_history_get"},
				"historyGet":         {Owner: "term", Name: "history_get", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_history_get"},
				"history_clear":      {Owner: "term", Name: "history_clear", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_term_history_clear"},
				"historyClear":       {Owner: "term", Name: "history_clear", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_term_history_clear"},
				"history_load":       {Owner: "term", Name: "history_load", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_term_history_load"},
				"historyLoad":        {Owner: "term", Name: "history_load", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeInt, LLVMFunc: "up_term_history_load"},
				"history_save":       {Owner: "term", Name: "history_save", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_term_history_save"},
				"historySave":        {Owner: "term", Name: "history_save", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_term_history_save"},
				"eof":                {Owner: "term", Name: "eof", IsStatic: true, Params: nil, ReturnType: TypeBool, LLVMFunc: "up_term_eof"},
				"read_line_prompt":   {Owner: "term", Name: "read_line_prompt", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_read_line_prompt"},
				"readLinePrompt":     {Owner: "term", Name: "read_line_prompt", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_term_read_line_prompt"},
				"confirm":            {Owner: "term", Name: "confirm", IsStatic: true, Params: []*Type{TypeString, TypeBool}, ReturnType: TypeBool, LLVMFunc: "up_term_confirm"},
				"pty_spawn":          {Owner: "term", Name: "pty_spawn", IsStatic: true, Params: []*Type{TypeString, TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_term_pty_spawn"},
				"ptySpawn":           {Owner: "term", Name: "pty_spawn", IsStatic: true, Params: []*Type{TypeString, TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_term_pty_spawn"},
				"pty_read":           {Owner: "term", Name: "pty_read", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_pty_read"},
				"ptyRead":            {Owner: "term", Name: "pty_read", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_pty_read"},
				"pty_write":          {Owner: "term", Name: "pty_write", IsStatic: true, Params: []*Type{TypeInt, TypeString}, ReturnType: TypeInt, LLVMFunc: "up_term_pty_write"},
				"ptyWrite":           {Owner: "term", Name: "pty_write", IsStatic: true, Params: []*Type{TypeInt, TypeString}, ReturnType: TypeInt, LLVMFunc: "up_term_pty_write"},
				"pty_resize":         {Owner: "term", Name: "pty_resize", IsStatic: true, Params: []*Type{TypeInt, TypeInt, TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_term_pty_resize"},
				"ptyResize":          {Owner: "term", Name: "pty_resize", IsStatic: true, Params: []*Type{TypeInt, TypeInt, TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_term_pty_resize"},
				"pty_alive":          {Owner: "term", Name: "pty_alive", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_term_pty_alive"},
				"ptyAlive":           {Owner: "term", Name: "pty_alive", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_term_pty_alive"},
				"pty_close":          {Owner: "term", Name: "pty_close", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_term_pty_close"},
				"ptyClose":           {Owner: "term", Name: "pty_close", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_term_pty_close"},
				"query_osc":          {Owner: "term", Name: "query_osc", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_query_osc"},
				"queryOsc":           {Owner: "term", Name: "query_osc", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_term_query_osc"},
			},
		},
		"asyncio": {
			Name: "asyncio",
			Functions: map[string]*BuiltinSysMethod{
				"write_file":     {Owner: "asyncio", Name: "write_file", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeInt, LLVMFunc: "up_asyncio_write_file", AsyncStartLLVM: "up_asyncio_start_write_file"},
				"read_file":      {Owner: "asyncio", Name: "read_file", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: TypeString, LLVMFunc: "up_asyncio_read_file", AsyncStartLLVM: "up_asyncio_start_read_file"},
				"copy_zero_copy": {Owner: "asyncio", Name: "copy_zero_copy", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeInt, LLVMFunc: "up_asyncio_copy_zero_copy", AsyncStartLLVM: "up_asyncio_start_copy_zero_copy"},
			},
		},
		"time": {
			Name: "time",
			Functions: map[string]*BuiltinSysMethod{
				"now_ms":    {Owner: "time", Name: "now_ms", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_time_now_ms"},
				"now_us":    {Owner: "time", Name: "now_us", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_time_now_us"},
				"now_ns":    {Owner: "time", Name: "now_ns", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_time_now_ns"},
				"now_sec":   {Owner: "time", Name: "now_sec", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_time_now_sec"},
				"since_ms":  {Owner: "time", Name: "since_ms", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_time_since_ms"},
				"since_ns":  {Owner: "time", Name: "since_ns", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_time_since_ns"},
				"sleep_ms":  {Owner: "time", Name: "sleep_ms", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_time_sleep_ms"},
				"sleep_us":  {Owner: "time", Name: "sleep_us", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_time_sleep_us"},
				"sleep_sec": {Owner: "time", Name: "sleep_sec", IsStatic: true, Params: []*Type{TypeFloat}, ReturnType: TypeNil, LLVMFunc: "up_time_sleep_sec"},
			},
		},
		"date": {
			Name: "date",
			Functions: map[string]*BuiltinSysMethod{
				"now":       {Owner: "date", Name: "now", IsStatic: true, Params: nil, ReturnType: tDate, LLVMFunc: "up_date_now"},
				"utc":       {Owner: "date", Name: "utc", IsStatic: true, Params: nil, ReturnType: tDate, LLVMFunc: "up_date_utc"},
				"from_unix": {Owner: "date", Name: "from_unix", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: tDate, LLVMFunc: "up_date_from_unix"},
				"of":        {Owner: "date", Name: "of", IsStatic: true, Params: []*Type{TypeInt, TypeInt, TypeInt, TypeInt, TypeInt, TypeInt}, ReturnType: tDate, LLVMFunc: "up_date_of"},
			},
		},
		"tcp": {
			Name: "tcp",
			Functions: map[string]*BuiltinSysMethod{
				"listen":  {Owner: "tcp", Name: "listen", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: tTcpListener, LLVMFunc: "up_tcp_bind"},
				"bind":    {Owner: "tcp", Name: "bind", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: tTcpListener, LLVMFunc: "up_tcp_bind"},
				"dial":    {Owner: "tcp", Name: "dial", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: tTcpStream, LLVMFunc: "up_tcp_connect"},
				"connect": {Owner: "tcp", Name: "connect", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: tTcpStream, LLVMFunc: "up_tcp_connect"},
			},
		},
		"udp": {
			Name: "udp",
			Functions: map[string]*BuiltinSysMethod{
				"bind": {Owner: "udp", Name: "bind", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: tUdpSocket, LLVMFunc: "up_sock_udp_bind"},
				"new":  {Owner: "udp", Name: "new", IsStatic: true, Params: nil, ReturnType: tUdpSocket, LLVMFunc: "up_sock_udp_new"},
			},
		},
		"net": {
			Name: "net",
			Functions: map[string]*BuiltinSysMethod{
				"listen":   {Owner: "net", Name: "listen", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: tTcpListener, LLVMFunc: "up_tcp_bind"},
				"dial":     {Owner: "net", Name: "dial", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: tTcpStream, LLVMFunc: "up_tcp_connect"},
				"udp_bind": {Owner: "net", Name: "udp_bind", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: tUdpSocket, LLVMFunc: "up_sock_udp_bind"},
				"udp_new":  {Owner: "net", Name: "udp_new", IsStatic: true, Params: nil, ReturnType: tUdpSocket, LLVMFunc: "up_sock_udp_new"},
			},
		},
		"socket": {
			Name: "socket",
			Functions: map[string]*BuiltinSysMethod{
				"udp_new":  {Owner: "socket", Name: "udp_new", IsStatic: true, Params: nil, ReturnType: tUdpSocket, LLVMFunc: "up_sock_udp_new"},
				"udp_bind": {Owner: "socket", Name: "udp_bind", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: tUdpSocket, LLVMFunc: "up_sock_udp_bind"},
			},
		},
		"http": {
			Name: "http",
			Functions: map[string]*BuiltinSysMethod{
				"bind": {Owner: "http", Name: "bind", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: tHttpServer, LLVMFunc: "up_http_bind"},
				"get":  {Owner: "http", Name: "get", IsStatic: true, Params: []*Type{TypeString, TypeInt, TypeString}, ReturnType: tHttpResponse, LLVMFunc: "up_http_get"},
				"post": {Owner: "http", Name: "post", IsStatic: true, Params: []*Type{TypeString, TypeInt, TypeString, TypeString}, ReturnType: tHttpResponse, LLVMFunc: "up_http_post"},
			},
		},
		"json": {
			Name: "json",
			Functions: map[string]*BuiltinSysMethod{
				"parse":     {Owner: "json", Name: "parse", IsStatic: true, Params: []*Type{TypeString}, ReturnType: tJson, LLVMFunc: "up_json_parse"},
				"object":    {Owner: "json", Name: "object", IsStatic: true, Params: nil, ReturnType: tJson, LLVMFunc: "up_json_object"},
				"array":     {Owner: "json", Name: "array", IsStatic: true, Params: nil, ReturnType: tJson, LLVMFunc: "up_json_array"},
				"from_map":  {Owner: "json", Name: "from_map", IsStatic: true, Params: []*Type{MapOf(TypeString, TypeWildcard)}, ReturnType: tJson, LLVMFunc: "up_json_from_map"},
				"stringify": {Owner: "json", Name: "stringify", IsStatic: true, Params: []*Type{tJson}, ReturnType: TypeString, LLVMFunc: "up_json_stringify"},
			},
		},
		"regex": {
			Name: "regex",
			Functions: map[string]*BuiltinSysMethod{
				"compile": {Owner: "regex", Name: "compile", IsStatic: true, Params: []*Type{TypeString}, ReturnType: tRegex, LLVMFunc: "up_regex_compile"},
			},
		},
		"log": {
			Name: "log",
			Functions: map[string]*BuiltinSysMethod{
				"set_level": {Owner: "log", Name: "set_level", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_log_set_level"},
				"level":     {Owner: "log", Name: "level", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_log_get_level"},
				"debug":     {Owner: "log", Name: "debug", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeNil, LLVMFunc: "up_log_debug"},
				"info":      {Owner: "log", Name: "info", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeNil, LLVMFunc: "up_log_info"},
				"warn":      {Owner: "log", Name: "warn", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeNil, LLVMFunc: "up_log_warn"},
				"error":     {Owner: "log", Name: "error", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeNil, LLVMFunc: "up_log_error"},
			},
		},
		"errors": {
			Name: "errors",
			Functions: map[string]*BuiltinSysMethod{
				"new":  {Owner: "errors", Name: "new", IsStatic: true, Params: []*Type{TypeInt, TypeString}, ReturnType: tError, LLVMFunc: "up_err_new"},
				"wrap": {Owner: "errors", Name: "wrap", IsStatic: true, Params: []*Type{tError, TypeString}, ReturnType: tError, LLVMFunc: "up_err_wrap"},
				"ok":   {Owner: "errors", Name: "ok", IsStatic: true, Params: nil, ReturnType: tError, LLVMFunc: "up_err_ok"},
			},
		},
		"thread": {
			Name: "thread",
			Functions: map[string]*BuiltinSysMethod{
				"sleep_ms": {Owner: "thread", Name: "sleep_ms", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_thread_sleep_ms"},
				"yield":    {Owner: "thread", Name: "yield", IsStatic: true, Params: nil, ReturnType: TypeNil, LLVMFunc: "up_thread_yield"},
				"id":       {Owner: "thread", Name: "id", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_thread_id"},
				"cpus":     {Owner: "thread", Name: "cpus", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_thread_cpus"},
			},
		},
		"accel": {
			Name: "accel",
			Functions: map[string]*BuiltinSysMethod{
				"simd_lanes": {Owner: "accel", Name: "simd_lanes", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_accel_simd_lanes"},
				"ilp_width":  {Owner: "accel", Name: "ilp_width", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_accel_ilp_width"},
				"dot_ilp":    {Owner: "accel", Name: "dot_ilp", IsStatic: true, Params: []*Type{tFloatList, tFloatList, TypeInt}, ReturnType: TypeFloat, LLVMFunc: "up_accel_dot_ilp"},
				"axpy":       {Owner: "accel", Name: "axpy", IsStatic: true, Params: []*Type{TypeFloat, tFloatList, tFloatList}, ReturnType: tFloatList, LLVMFunc: "up_accel_axpy"},
			},
		},
		"dynlib": {
			Name: "dynlib",
			Functions: map[string]*BuiltinSysMethod{
				"open": {Owner: "dynlib", Name: "open", IsStatic: true, Params: []*Type{TypeString}, ReturnType: tDynLib, LLVMFunc: "up_dynlib_open"},
			},
		},
		"bytes": {
			Name: "bytes",
			Functions: map[string]*BuiltinSysMethod{
				"alloc":    {Owner: "bytes", Name: "alloc", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: tBytes, LLVMFunc: "up_bytes_alloc"},
				"from_str": {Owner: "bytes", Name: "from_str", IsStatic: true, Params: []*Type{TypeString}, ReturnType: tBytes, LLVMFunc: "up_bytes_from_str"},
			},
		},
		"bits": {
			Name: "bits",
			Functions: map[string]*BuiltinSysMethod{
				"popcount": {Owner: "bits", Name: "popcount", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_popcount"},
				"clz":      {Owner: "bits", Name: "clz", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_clz"},
				"ctz":      {Owner: "bits", Name: "ctz", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_ctz"},
				"rotl":     {Owner: "bits", Name: "rotl", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_rotl"},
				"rotr":     {Owner: "bits", Name: "rotr", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_rotr"},
				"bswap32":  {Owner: "bits", Name: "bswap32", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_bswap32"},
				"bswap64":  {Owner: "bits", Name: "bswap64", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_bswap64"},
				"get":      {Owner: "bits", Name: "get", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_bits_get"},
				"set":      {Owner: "bits", Name: "set", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_set"},
				"clear":    {Owner: "bits", Name: "clear", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_clear"},
				"toggle":   {Owner: "bits", Name: "toggle", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_toggle"},
				"extract":  {Owner: "bits", Name: "extract", IsStatic: true, Params: []*Type{TypeInt, TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_extract"},
				"insert":   {Owner: "bits", Name: "insert", IsStatic: true, Params: []*Type{TypeInt, TypeInt, TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_bits_insert"},
			},
		},
		"crypto": {
			Name: "crypto",
			Functions: map[string]*BuiltinSysMethod{
				"sha256":        {Owner: "crypto", Name: "sha256", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_crypto_sha256"},
				"hmac_sha256":   {Owner: "crypto", Name: "hmac_sha256", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeString, LLVMFunc: "up_crypto_hmac_sha256"},
				"chacha20_xor":  {Owner: "crypto", Name: "chacha20_xor", IsStatic: true, Params: []*Type{TypeString, TypeString, TypeInt, TypeString}, ReturnType: TypeString, LLVMFunc: "up_crypto_chacha20_xor"},
				"random_bytes":  {Owner: "crypto", Name: "random_bytes", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: tBytes, LLVMFunc: "up_crypto_random_bytes"},
				"base64_encode": {Owner: "crypto", Name: "base64_encode", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_crypto_b64_enc"},
				"base64_decode": {Owner: "crypto", Name: "base64_decode", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_crypto_b64_dec"},
				"b64_enc":       {Owner: "crypto", Name: "b64_enc", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_crypto_b64_enc"},
				"b64_dec":       {Owner: "crypto", Name: "b64_dec", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_crypto_b64_dec"},
				"hex_encode":    {Owner: "crypto", Name: "hex_encode", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_crypto_hex_enc"},
				"hex_decode":    {Owner: "crypto", Name: "hex_decode", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_crypto_hex_dec"},
				"hex_enc":       {Owner: "crypto", Name: "hex_enc", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_crypto_hex_enc"},
				"hex_dec":       {Owner: "crypto", Name: "hex_dec", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeString, LLVMFunc: "up_crypto_hex_dec"},
				"const_time_eq": {Owner: "crypto", Name: "const_time_eq", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeBool, LLVMFunc: "up_crypto_const_eq"},
				"const_eq":      {Owner: "crypto", Name: "const_eq", IsStatic: true, Params: []*Type{TypeString, TypeString}, ReturnType: TypeBool, LLVMFunc: "up_crypto_const_eq"},
			},
		},
		"scheduler": {
			Name: "scheduler",
			Functions: map[string]*BuiltinSysMethod{
				"new": {Owner: "scheduler", Name: "new", IsStatic: true, Params: nil, ReturnType: tScheduler, LLVMFunc: "up_sched_new"},
			},
		},
		"signal": {
			Name: "signal",
			Functions: map[string]*BuiltinSysMethod{
				"SIGINT":   {Owner: "signal", Name: "SIGINT", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_int"},
				"SIGTERM":  {Owner: "signal", Name: "SIGTERM", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_term"},
				"SIGUSR1":  {Owner: "signal", Name: "SIGUSR1", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_usr1"},
				"SIGUSR2":  {Owner: "signal", Name: "SIGUSR2", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_usr2"},
				"SIGHUP":   {Owner: "signal", Name: "SIGHUP", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_hup"},
				"sig_int":  {Owner: "signal", Name: "sig_int", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_int"},
				"sig_term": {Owner: "signal", Name: "sig_term", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_term"},
				"sig_usr1": {Owner: "signal", Name: "sig_usr1", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_usr1"},
				"sig_usr2": {Owner: "signal", Name: "sig_usr2", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_usr2"},
				"sig_hup":  {Owner: "signal", Name: "sig_hup", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_hup"},
				"watch":    {Owner: "signal", Name: "watch", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_sig_watch"},
				"listen":   {Owner: "signal", Name: "listen", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_sig_watch"},
				"received": {Owner: "signal", Name: "received", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_sig_received"},
				"clear":    {Owner: "signal", Name: "clear", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_sig_clear"},
				"raise":    {Owner: "signal", Name: "raise", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_sig_raise"},
				"wait":     {Owner: "signal", Name: "wait", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_sig_wait"},
			},
		},
		"signals": {
			Name: "signals",
			Functions: map[string]*BuiltinSysMethod{
				"SIGINT":   {Owner: "signals", Name: "SIGINT", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_int"},
				"SIGTERM":  {Owner: "signals", Name: "SIGTERM", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_term"},
				"SIGUSR1":  {Owner: "signals", Name: "SIGUSR1", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_usr1"},
				"SIGUSR2":  {Owner: "signals", Name: "SIGUSR2", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_usr2"},
				"SIGHUP":   {Owner: "signals", Name: "SIGHUP", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_hup"},
				"sig_int":  {Owner: "signals", Name: "sig_int", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_int"},
				"sig_term": {Owner: "signals", Name: "sig_term", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_term"},
				"sig_usr1": {Owner: "signals", Name: "sig_usr1", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_usr1"},
				"sig_usr2": {Owner: "signals", Name: "sig_usr2", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_usr2"},
				"sig_hup":  {Owner: "signals", Name: "sig_hup", IsStatic: true, Params: nil, ReturnType: TypeInt, LLVMFunc: "up_sig_hup"},
				"watch":    {Owner: "signals", Name: "watch", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_sig_watch"},
				"listen":   {Owner: "signals", Name: "listen", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_sig_watch"},
				"received": {Owner: "signals", Name: "received", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_sig_received"},
				"clear":    {Owner: "signals", Name: "clear", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_sig_clear"},
				"raise":    {Owner: "signals", Name: "raise", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_sig_raise"},
				"wait":     {Owner: "signals", Name: "wait", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeBool, LLVMFunc: "up_sig_wait"},
			},
		},
		"shm": {
			Name: "shm",
			Functions: map[string]*BuiltinSysMethod{
				"create": {Owner: "shm", Name: "create", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: ClassOf("SharedMem"), LLVMFunc: "up_shm_create"},
				"open":   {Owner: "shm", Name: "open", IsStatic: true, Params: []*Type{TypeString, TypeInt}, ReturnType: ClassOf("SharedMem"), LLVMFunc: "up_shm_open"},
				"unlink": {Owner: "shm", Name: "unlink", IsStatic: true, Params: []*Type{TypeString}, ReturnType: TypeBool, LLVMFunc: "up_shm_unlink"},
			},
		},
		"random": {
			Name: "random",
			Functions: map[string]*BuiltinSysMethod{
				"seed":        {Owner: "random", Name: "seed", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: TypeNil, LLVMFunc: "up_rand_seed"},
				"u64":         {Owner: "random", Name: "u64", IsStatic: true, Params: nil, ReturnType: TypeUint64, LLVMFunc: "up_rand_u64"},
				"int":         {Owner: "random", Name: "int", IsStatic: true, Params: []*Type{TypeInt, TypeInt}, ReturnType: TypeInt, LLVMFunc: "up_rand_int"},
				"float":       {Owner: "random", Name: "float", IsStatic: true, Params: nil, ReturnType: TypeFloat, LLVMFunc: "up_rand_float"},
				"range_float": {Owner: "random", Name: "range_float", IsStatic: true, Params: []*Type{TypeFloat, TypeFloat}, ReturnType: TypeFloat, LLVMFunc: "up_rand_range_float"},
				"bool":        {Owner: "random", Name: "bool", IsStatic: true, Params: nil, ReturnType: TypeBool, LLVMFunc: "up_rand_bool"},
				"bytes":       {Owner: "random", Name: "bytes", IsStatic: true, Params: []*Type{TypeInt}, ReturnType: tBytes, LLVMFunc: "up_rand_bytes"},
			},
		},
	}
	registerCamelAliases := func(m map[string]*BuiltinSysMethod) {
		add := make(map[string]*BuiltinSysMethod)
		for k, v := range m {
			var b []byte
			upNext := false
			hasUnderscore := false
			for i := 0; i < len(k); i++ {
				ch := k[i]
				if ch == '_' {
					hasUnderscore = true
					upNext = true
					continue
				}
				if upNext && ch >= 'a' && ch <= 'z' {
					ch -= 32
				}
				upNext = false
				b = append(b, ch)
			}
			if hasUnderscore {
				camel := string(b)
				if _, exists := m[camel]; !exists {
					add[camel] = v
				}
			}
		}
		for k, v := range add {
			m[k] = v
		}
	}
	for _, mod := range BuiltinStdModules {
		registerCamelAliases(mod.Functions)
	}
	for _, cls := range BuiltinSysClasses {
		registerCamelAliases(cls.StaticMap)
		registerCamelAliases(cls.MethodMap)
	}
	registerCamelAliases(BuiltinStringMethods)
}

func IsStdlibModule(name string) bool {
	_, ok := BuiltinStdModules[name]
	return ok
}
