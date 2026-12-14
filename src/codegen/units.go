package codegen

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"strings"

	"github.com/KennethanCeyer/up/src/ast"
	"github.com/KennethanCeyer/up/src/optimizer"
	"github.com/KennethanCeyer/up/src/types"
)

type CompilationUnit struct {
	Name string
	Hash string
	IR   string
}

type SplitModule struct {
	RuntimeUnit CompilationUnit
	Units       []CompilationUnit
}

// runtimeExternalDecls lists external declarations for runtime symbols when compiling split units.
const runtimeExternalDecls = `
declare ptr @malloc(i64)
declare ptr @calloc(i64, i64)
declare ptr @realloc(ptr, i64)
declare void @free(ptr)
declare i32 @pthread_create(ptr, ptr, ptr, ptr)
declare i32 @pthread_join(i64, ptr)
declare i32 @pthread_detach(i64)
declare void @up_flow_detach(ptr)
declare ptr @up_str_clone_raw(ptr)
declare ptr @up_str_adopt_raw(ptr)
declare i64 @up_list_append_all(i64, i64)
declare i64 @up_list_union(i64, i64, i8)
declare i64 @up_list_intersect(i64, i64, i8)
declare i64 @up_gmap_merge_into(i64, i64)
declare i64 @up_gmap_union(i64, i64)
declare i64 @up_gmap_intersect(i64, i64)
declare void @up_fd_deinit(i64)
declare void @up_uring_cleanup(i64)
declare void @up_sock_deinit(i64)
declare double @llvm.sqrt.f64(double)
declare double @llvm.fabs.f64(double)
declare double @llvm.pow.f64(double, double)
declare double @llvm.floor.f64(double)
declare i64 @up_floordiv_i64(i64, i64, i32, i32)
declare i64 @up_pow_i64(i64, i64)
declare <4 x double> @up_simd_fma(<4 x double>, <4 x double>, <4 x double>)
declare <4 x double> @up_simd_relu(<4 x double>)
declare <4 x double> @up_simd_clamp(<4 x double>, double, double)
declare <4 x double> @up_simd_sqrt(<4 x double>)
declare <4 x double> @up_simd_abs(<4 x double>)
declare <4 x double> @up_simd_max(<4 x double>, <4 x double>)
declare <4 x double> @up_simd_min(<4 x double>, <4 x double>)
declare double @up_simd_norm(<4 x double>)
declare double @up_vec_dot_f64(i64, i64, i32, i32)
declare double @up_vec_sum_f64(i64)
declare double @up_vec_min_f64(i64, i32, i32)
declare double @up_vec_max_f64(i64, i32, i32)
declare i64 @up_vec_add_f64(i64, i64)
declare i64 @up_vec_sub_f64(i64, i64)
declare i64 @up_vec_mul_f64(i64, i64)
declare i64 @up_vec_div_f64(i64, i64)
declare i64 @up_vec_scale_f64(i64, double)
declare i64 @up_vec_fma_f64(i64, i64, i64)
declare i64 @up_vec_abs_f64(i64)
declare i64 @up_vec_sqrt_f64(i64)
declare i64 @up_vec_clamp_f64(i64, double, double)
declare i64 @up_vec_relu_f64(i64)
declare i64 @up_vec_sigmoid_f64(i64)
declare i64 @up_vec_softmax_f64(i64)
declare double @up_vec_norm_f64(i64)
declare i64 @up_vec_sum_i64(i64)
declare i64 @up_vec_dot_i64(i64, i64, i32, i32)
declare i64 @up_vec_min_i64(i64, i32, i32)
declare i64 @up_vec_max_i64(i64, i32, i32)
declare i64 @up_vec_add_i64(i64, i64)
declare i64 @up_vec_sub_i64(i64, i64)
declare i64 @up_vec_mul_i64(i64, i64)
declare i64 @up_vec_scale_i64(i64, i64)
declare i64 @up_matmul_f64(i64, i64, i32, i32)
declare i64 @up_accel_simd_lanes()
declare i64 @up_accel_ilp_width()
declare double @up_accel_dot_ilp(i64, i64, i64)
declare i64 @up_accel_axpy(double, i64, i64)
declare i64 @up_atomic_inc(ptr)
declare i64 @up_atomic_dec(ptr)
declare ptr @up_atomic_and(ptr, i64)
declare ptr @up_atomic_or(ptr, i64)
declare ptr @up_atomic_xor(ptr, i64)
declare i64 @up_atomic_min(ptr, i64)
declare i64 @up_atomic_max(ptr, i64)

%UpTaskBase = type { i64, i8, i8, i8, ptr, i8 }
%UpFlowBox = type { %UpTaskBase, i64 }
%UpTypeMeta = type { i32, ptr, ptr, i64, i64, ptr, ptr, i64, ptr }

declare i32 @_setjmp(ptr) returns_twice
declare void @up_flow_fail_throw(ptr, i32, i32) noreturn
declare ptr @up_flow_err_jmp_ptr()
declare void @up_flow_err_set_active(i8)
declare ptr @up_flow_err_take_msg()
declare void @up_flow_set_err(ptr, ptr)
declare i1 @up_flow_is_err(ptr)
declare ptr @up_flow_error_str(ptr)
declare void @up_flow_assert_ok(ptr, i32, i32)
declare ptr @up_flow_make_ready(i32, i64)
declare ptr @up_flow_make_err(i32, ptr)

declare i64 @up_gmap_new(i8, i8)
declare i64 @up_gmap_set(i64, i64, i64)
declare i64 @up_gmap_get(i64, i64)
declare i1 @up_gmap_has(i64, i64)
declare i1 @up_gmap_delete(i64, i64)
declare i64 @up_gmap_take(i64, i64)
declare i64 @up_gmap_len(i64)
declare i64 @up_gmap_keys(i64, i64)
declare i64 @up_gmap_hash(i64)
declare i64 @up_gmap_freeze(i64)
declare i1 @up_gmap_is_frozen(i64)
declare i1 @up_gmap_eq(i64, i64)

declare void @up_frame_push(ptr, i32, i32)
declare void @up_frame_pop()
declare ptr @up_stacktrace()
declare void @up_panic(ptr, i32, i32) noreturn
declare i1 @up_task_is_done(ptr)
declare void @up_task_mark_done(ptr)
declare void @up_flow_discard(ptr)

declare void @up_thread_sleep_ms(i64)
declare void @up_thread_yield()
declare i64 @up_thread_id()
declare i64 @up_thread_cpus()

declare ptr @up_chan_new(i64)
declare ptr @up_chan_send(ptr, i64)
declare i64 @up_chan_recv(ptr)
declare ptr @up_chan_close(ptr)
declare i1 @up_chan_is_closed(ptr)

declare ptr @up_typeinfo_name(ptr)
declare ptr @up_typeinfo_kind(ptr)
declare i64 @up_typeinfo_size(ptr)
declare i64 @up_typeinfo_id(ptr)
declare i64 @up_typeinfo_field_count(ptr)
declare ptr @up_typeinfo_field_name(ptr, i64)
declare ptr @up_typeinfo_field_type(ptr, i64)
declare i1 @up_typeinfo_has_field(ptr, ptr)
declare i64 @up_typeinfo_method_count(ptr)
declare ptr @up_typeinfo_method_name(ptr, i64)
declare i1 @up_typeinfo_has_method(ptr, ptr)

declare i32 @up_scope_enter()
declare i32 @up_scope_current()
declare i32 @up_scope_parent(i32)
declare void @up_scope_add_task(i32, ptr)
declare void @up_scope_exit(i32)
declare i64 @up_alloc(i32, i32, ptr, i64, ptr, ptr, i32, i32)
declare void @up_register_type_parents(ptr, i32)
declare i32 @up_handle_type_id(i64)
declare ptr @up_deref(i64, i32, i32, i32)
declare void @up_mark_shared(i64)
declare void @up_mark_shared_if_outer(i64, i32)
declare i32 @up_handle_owner_scope(i64)
declare void @up_promote(i64, i32)
declare void @up_take_handle(i64)
declare void @up_str_promote(ptr, i32)
declare void @up_str_demote_if_unique(ptr)
declare void @up_str_mark_shared(ptr)
declare ptr @up_str_overwrite(ptr, ptr, i32, i1)
declare void @up_overwrite(i64, i64, i32)
declare void @up_down_handle(i64, i32, i32)
declare i8 @up_is_alive(i64)
declare i64 @up_weak_lock(i64)
declare i64 @up_mem_live()
declare i64 @up_mem_str_live()
declare i64 @up_mem_freed()
declare void @up_verify_no_leaks()
declare void @up_thread_cleanup()
declare void @up_task_join_base(ptr, i32, i32)
declare void @up_task_join_group(ptr)
declare void @up_env_init(i32, ptr)

declare i1 @up_str_contains(ptr, ptr)
declare i1 @up_str_starts_with(ptr, ptr)
declare i1 @up_str_ends_with(ptr, ptr)
declare i64 @up_str_index_of(ptr, ptr)
declare ptr @up_str_slice(ptr, i64, i64)
declare ptr @up_str_trim(ptr)
declare ptr @up_str_replace(ptr, ptr, ptr)
declare i64 @up_str_split(ptr, ptr)
declare ptr @up_str_to_upper(ptr)
declare ptr @up_str_to_lower(ptr)
declare i64 @up_str_to_int(ptr)
declare double @up_str_to_float(ptr)

declare ptr @up_cancel_new()
declare ptr @up_cancel_trigger(ptr)
declare ptr @up_cancel_after_ms(ptr, i64)
declare i1 @up_cancel_is_cancelled(ptr)

declare i64 @up_fgroup_new()
declare i64 @up_fgroup_add(i64, ptr)
declare i64 @up_fgroup_wait_all(i64)
declare i64 @up_fgroup_wait_any(i64)
declare i64 @up_fgroup_cancel(i64)
declare ptr @up_fgroup_token(i64)
declare ptr @up_fgroup_chan(i64, i64)
declare i64 @up_fgroup_count(i64)
declare i64 @up_fgroup_done_count(i64)

declare i64 @up_strbuf_new()
declare i64 @up_strbuf_append(i64, ptr)
declare i64 @up_strbuf_append_line(i64, ptr)
declare i64 @up_strbuf_append_int(i64, i64)
declare i64 @up_strbuf_append_byte(i64, i8)
declare i64 @up_strbuf_len(i64)
declare i64 @up_strbuf_clear(i64)
declare ptr @up_strbuf_str(i64)

declare i64 @up_map_new()
declare i64 @up_map_set(i64, ptr, ptr)
declare ptr @up_map_get(i64, ptr)
declare i1 @up_map_has(i64, ptr)
declare i1 @up_map_delete(i64, ptr)
declare i64 @up_map_len(i64)
declare i64 @up_map_keys(i64)

declare ptr @up_env_get(ptr)
declare i1 @up_env_has(ptr)
declare i1 @up_env_set(ptr, ptr)
declare i64 @up_env_args()
declare ptr @up_env_cwd()
declare void @up_env_exit(i64)
declare i64 @up_proc_exec(ptr)
declare ptr @up_proc_capture(ptr)
declare i1 @up_fs_exists(ptr)
declare i1 @up_fs_mkdir(ptr)
declare ptr @up_fs_temp_dir()

declare i64 @up_dynlib_open(ptr)
declare i1 @up_dynlib_is_valid(i64)
declare i64 @up_dynlib_sym(i64, ptr)
declare i64 @up_dynlib_call0(i64, i64)
declare i64 @up_dynlib_call1(i64, i64, i64)
declare i64 @up_dynlib_call2(i64, i64, i64, i64)
declare i64 @up_dynlib_call3(i64, i64, i64, i64, i64)
declare i64 @up_dynlib_call_str1(i64, i64, ptr)
declare double @up_dynlib_call_f64_1(i64, i64, double)

declare i64 @up_json_parse(ptr)
declare i64 @up_json_object()
declare i64 @up_json_array()
declare i1 @up_json_is_valid(i64)
declare ptr @up_json_kind(i64)
declare i64 @up_json_get(i64, ptr)
declare i64 @up_json_at(i64, i64)
declare i1 @up_json_has(i64, ptr)
declare i64 @up_json_len(i64)
declare ptr @up_json_as_str(i64)
declare i64 @up_json_as_int(i64)
declare double @up_json_as_float(i64)
declare i1 @up_json_as_bool(i64)
declare i1 @up_json_is_null(i64)
declare i64 @up_json_set_str(i64, ptr, ptr)
declare i64 @up_json_set_int(i64, ptr, i64)
declare i64 @up_json_set_float(i64, ptr, double)
declare i64 @up_json_set_bool(i64, ptr, i1)
declare i64 @up_json_set(i64, ptr, i64)
declare i64 @up_json_push_str(i64, ptr)
declare i64 @up_json_push_int(i64, i64)
declare i64 @up_json_push(i64, i64)
declare ptr @up_json_stringify(i64)

declare i64 @up_regex_compile(ptr)
declare i1 @up_regex_is_valid(i64)
declare i1 @up_regex_is_match(i64, ptr)
declare ptr @up_regex_find(i64, ptr)
declare i64 @up_regex_find_index(i64, ptr)
declare i64 @up_regex_count(i64, ptr)
declare ptr @up_regex_replace_all(i64, ptr, ptr)

declare double @up_math_pi()
declare double @up_math_e()
declare double @up_math_sin(double)
declare double @up_math_cos(double)
declare double @up_math_tan(double)
declare double @up_math_asin(double)
declare double @up_math_acos(double)
declare double @up_math_atan(double)
declare double @up_math_atan2(double, double)
declare double @up_math_exp(double)
declare double @up_math_log(double)
declare double @up_math_log2(double)
declare double @up_math_log10(double)
declare double @up_math_pow(double, double)
declare double @up_math_sqrt(double)
declare double @up_math_floor(double)
declare double @up_math_ceil(double)
declare double @up_math_round(double)
declare double @up_math_clamp(double, double, double)
declare ptr @up_strings_join(i64, ptr)
declare ptr @up_strings_repeat(ptr, i64)
declare ptr @up_strings_pad_left(ptr, i64, ptr)
declare ptr @up_strings_pad_right(ptr, i64, ptr)
declare i64 @up_os_pid()
declare i64 @up_os_ppid()
declare ptr @up_os_hostname()
declare ptr @up_os_platform()
declare ptr @up_path_join(ptr, ptr)
declare ptr @up_path_base(ptr)
declare ptr @up_path_dir(ptr)
declare ptr @up_path_ext(ptr)
declare i1 @up_path_is_abs(ptr)
declare i1 @up_fs_rename(ptr, ptr)
declare ptr @up_rwlock_new()
declare ptr @up_rwlock_rdlock(ptr)
declare ptr @up_rwlock_wrlock(ptr)
declare ptr @up_rwlock_unlock(ptr)
declare i64 @up_sock_udp_new()
declare i64 @up_sock_udp_bind(ptr, i64)
declare i64 @up_sock_fd(i64)
declare i64 @up_sock_port(i64)
declare i64 @up_sock_send_to(i64, ptr, i64, ptr)
declare ptr @up_sock_recv_from(i64, i64)
declare i64 @up_err_new(i64, ptr)
declare i64 @up_err_ok()
declare i64 @up_err_wrap(i64, ptr)
declare i64 @up_err_code(i64)
declare ptr @up_err_msg(i64)
declare i1 @up_err_is_ok(i64)
declare i1 @up_err_is_err(i64)
declare void @up_log_set_level(i64)
declare i64 @up_log_get_level()
declare void @up_log_debug(ptr)
declare void @up_log_info(ptr)
declare void @up_log_warn(ptr)
declare void @up_log_error(ptr)
declare i64 @up_asyncio_write_file(ptr, ptr)
declare ptr @up_asyncio_read_file(ptr, i64)
declare i64 @up_asyncio_copy_zero_copy(ptr, ptr)
declare ptr @up_asyncio_start_write_file(ptr, ptr)
declare ptr @up_asyncio_start_read_file(ptr, i64)
declare ptr @up_asyncio_start_copy_zero_copy(ptr, ptr)
declare void @up_asyncio_complete(ptr)
declare ptr @up_format_int_hex(i64, i1)
declare ptr @up_format_int_pad(i64, i64)
declare ptr @up_format_dynamic(ptr, i64)
declare void @up_io_print(ptr)
declare void @up_io_println(ptr)
declare void @up_io_eprint(ptr)
declare void @up_io_eprintln(ptr)
declare void @up_io_flush()
declare ptr @up_io_read_line()
declare ptr @up_io_input(ptr)
declare ptr @up_io_read_all()
declare i64 @up_io_read_byte()
declare void @up_io_cursor_move(i64, i64)
declare void @up_io_cursor_up(i64)
declare void @up_io_cursor_down(i64)
declare void @up_io_cursor_left(i64)
declare void @up_io_cursor_right(i64)
declare void @up_io_cursor_save()
declare void @up_io_cursor_restore()
declare void @up_io_cursor_hide()
declare void @up_io_cursor_show()
declare void @up_io_clear()
declare void @up_io_clear_line()
declare i1 @up_io_is_tty()
declare i64 @up_io_term_width()
declare i64 @up_io_term_height()
declare i64 @up_file_tell(i64)
declare i64 @up_file_seek_cur(i64, i64)
declare i64 @up_file_seek_end(i64, i64)
declare i64 @up_file_flush(i64)
declare i64 @up_time_now_ns()
declare i64 @up_time_now_us()
declare i64 @up_time_now_ms()
declare i64 @up_time_now_sec()
declare i64 @up_time_since_ms(i64)
declare i64 @up_time_since_ns(i64)
declare void @up_time_sleep_ms(i64)
declare void @up_time_sleep_us(i64)
declare void @up_time_sleep_sec(double)
declare i64 @up_date_now()
declare i64 @up_date_utc()
declare i64 @up_date_from_unix(i64)
declare i64 @up_date_of(i64, i64, i64, i64, i64, i64)
declare i64 @up_date_year(i64)
declare i64 @up_date_month(i64)
declare i64 @up_date_day(i64)
declare i64 @up_date_hour(i64)
declare i64 @up_date_minute(i64)
declare i64 @up_date_second(i64)
declare i64 @up_date_weekday(i64)
declare i64 @up_date_unix(i64)
declare ptr @up_date_iso(i64)
declare ptr @up_date_format_date(i64)
declare ptr @up_date_format_time(i64)
declare i64 @up_date_add_days(i64, i64)
declare i64 @up_date_add_seconds(i64, i64)
declare i64 @up_date_diff_seconds(i64, i64)
declare ptr @up_try_push()
declare void @up_try_pop()
declare void @up_throw_code_msg(i64, ptr, i32, i32) noreturn
declare void @up_throw_error(i64, i32, i32) noreturn
declare void @up_exc_rethrow(i32, i32) noreturn
declare void @up_assert_fail(ptr, i32, i32) noreturn
declare i64 @up_bits_popcount(i64)
declare i64 @up_bits_clz(i64)
declare i64 @up_bits_ctz(i64)
declare i64 @up_bits_rotl(i64, i64)
declare i64 @up_bits_rotr(i64, i64)
declare i64 @up_bits_bswap32(i64)
declare i64 @up_bits_bswap64(i64)
declare i1 @up_bits_get(i64, i64)
declare i64 @up_bits_set(i64, i64)
declare i64 @up_bits_clear(i64, i64)
declare i64 @up_bits_toggle(i64, i64)
declare i64 @up_bits_extract(i64, i64, i64)
declare i64 @up_bits_insert(i64, i64, i64, i64)
declare i64 @up_bytes_alloc(i64)
declare i64 @up_bytes_from_str(ptr)
declare i64 @up_bytes_len(i64)
declare i64 @up_bytes_get(i64, i64)
declare i64 @up_bytes_set(i64, i64, i64)
declare i64 @up_bytes_read_u16_le(i64, i64)
declare i64 @up_bytes_write_u16_le(i64, i64, i64)
declare i64 @up_bytes_read_i16_le(i64, i64)
declare i64 @up_bytes_write_i16_le(i64, i64, i64)
declare i64 @up_bytes_read_u32_le(i64, i64)
declare i64 @up_bytes_write_u32_le(i64, i64, i64)
declare i64 @up_bytes_read_u32_be(i64, i64)
declare i64 @up_bytes_write_u32_be(i64, i64, i64)
declare i64 @up_bytes_slice(i64, i64, i64)
declare i64 @up_bytes_copy_from(i64, i64, i64, i64, i64)
declare i64 @up_bytes_xor(i64, i64)
declare ptr @up_bytes_to_str(i64)
declare ptr @up_bytes_to_hex(i64)
declare ptr @up_crypto_sha256(ptr)
declare ptr @up_crypto_hmac_sha256(ptr, ptr)
declare ptr @up_crypto_chacha20_xor(ptr, ptr, i64, ptr)
declare i64 @up_crypto_random_bytes(i64)
declare ptr @up_crypto_b64_enc(ptr)
declare ptr @up_crypto_b64_dec(ptr)
declare ptr @up_crypto_hex_enc(ptr)
declare ptr @up_crypto_hex_dec(ptr)
declare i1 @up_crypto_const_eq(ptr, ptr)
declare i64 @up_sched_new()
declare void @up_sched_deinit(i64)
declare i64 @up_sched_watch_read(i64, i64, i64)
declare i64 @up_sched_watch_write(i64, i64, i64)
declare i64 @up_sched_unwatch(i64, i64)
declare i64 @up_sched_poll(i64, i64)
declare i64 @up_sched_ready_tag(i64, i64)
declare i64 @up_sig_hup()
declare i64 @up_sig_int()
declare i64 @up_sig_usr1()
declare i64 @up_sig_usr2()
declare i64 @up_sig_term()
declare i1 @up_sig_watch(i64)
declare i1 @up_sig_received(i64)
declare void @up_sig_clear(i64)
declare i1 @up_sig_raise(i64)
declare i1 @up_sig_wait(i64, i64)
declare i64 @up_tpool_new(i64)
declare i64 @up_tpool_workers(i64)
declare void @up_tpool_close(i64)
declare i64 @up_tpool_map_exec(i64, i64, ptr, i64, i8, i8)
declare i64 @up_ppool_new(i64)
declare i64 @up_ppool_workers(i64)
declare void @up_ppool_close(i64)
declare i64 @up_ppool_map_exec(i64, i64, ptr, i64, i8)
declare i64 @up_watch_new(i64, i8)
declare i64 @up_watch_get(i64)
declare void @up_watch_set(i64, i64)
declare void @up_watch_sub(i64, ptr, i8)
declare void @up_watch_clear(i64)
declare i64 @up_watch_count(i64)
declare i64 @up_exc_take_error()

declare i64 @up_list_new(i32, i64, i64, i8, i32, i32)
declare ptr @up_list_elem_ptr(i64, i64, i32, i32)
declare ptr @up_list_elem_ptr_8(i64, i64, i32, i32)
declare ptr @up_list_push_slot(i64, i32, i32)
declare ptr @up_list_pop_slot(i64, i32, i32)
declare i64 @up_list_len(i64, i32, i32)
declare i64 @up_list_fit_array(i64, i64, i64, i8, i32, i32)
declare i64 @up_list_repeat(i64, i64, i32, i32)
declare i64 @up_hash_i64(i64)
declare i64 @up_hash_f64(double)
declare i64 @up_hash_str(ptr)
declare i64 @up_list_hash(i64)
declare i64 @up_list_freeze(i64)
declare i1 @up_list_is_frozen(i64)
declare i1 @up_list_eq(i64, i64)

declare ptr @up_str_concat(ptr, ptr)
declare i64 @up_str_len(ptr)
declare i8 @up_str_byte_at(ptr, i64, i32, i32)
declare i32 @up_str_cmp(ptr, ptr)
declare ptr @up_int_to_str(i64)
declare ptr @up_float_to_str(double)
declare ptr @up_format_float(double, i64)
declare ptr @up_bool_to_str(i8)
declare ptr @up_byte_to_str(i8)
declare ptr @up_handle_to_str(i64)
declare i64 @up_clock_ms()
declare i64 @up_div_i64(i64, i64, i32, i32)
declare i64 @up_mod_i64(i64, i64, i32, i32)

declare i64 @syscall(i64, ...)
declare <4 x double> @up_simd_make(double, double, double, double)
declare <4 x double> @up_simd_splat(double)
declare <4 x double> @up_simd_add(<4 x double>, <4 x double>)
declare <4 x double> @up_simd_sub(<4 x double>, <4 x double>)
declare <4 x double> @up_simd_mul(<4 x double>, <4 x double>)
declare <4 x double> @up_simd_div(<4 x double>, <4 x double>)
declare <4 x double> @up_simd_scale(<4 x double>, double)
declare double @up_simd_sum(<4 x double>)
declare double @up_simd_dot(<4 x double>, <4 x double>)
declare double @up_simd_lane(<4 x double>, i64)

declare ptr @up_atomic_new(i64)
declare i64 @up_atomic_load(ptr)
declare ptr @up_atomic_store(ptr, i64)
declare ptr @up_atomic_add(ptr, i64)
declare ptr @up_atomic_sub(ptr, i64)
declare i64 @up_atomic_swap(ptr, i64)
declare i1 @up_atomic_cas(ptr, i64, i64)

declare ptr @up_lock_new()
declare ptr @up_lock_acquire(ptr)
declare ptr @up_lock_release(ptr)
declare i1 @up_lock_try(ptr)

declare i64 @up_file_open(ptr, ptr)
declare i64 @up_file_fd(i64)
declare i64 @up_file_write(i64, ptr)
declare ptr @up_file_read(i64, i64)
declare i64 @up_file_seek(i64, i64)
declare i64 @up_file_size(i64)
declare i64 @up_file_copy_to(i64, i64)
declare ptr @up_file_read_all(ptr)
declare i64 @up_file_write_all(ptr, ptr)
declare i1 @up_file_remove(ptr)

declare i64 @up_uring_new(i64)
declare i64 @up_uring_prep_nop(i64, i64)
declare i64 @up_uring_prep_write(i64, i64, ptr, i64)
declare i64 @up_uring_prep_read(i64, i64, i64, i64)
declare i64 @up_uring_submit(i64)
declare i64 @up_uring_wait(i64, i64)
declare i64 @up_uring_last_res(i64)
declare ptr @up_uring_read_str(i64)

declare i64 @up_tcp_bind(ptr, i64)
declare i64 @up_tcp_port(i64)
declare i64 @up_tcp_accept(i64)
declare i64 @up_tcp_connect(ptr, i64)
declare i64 @up_tcp_write(i64, ptr)
declare ptr @up_tcp_read(i64, i64)
declare i64 @up_tcp_send_file(i64, i64)
declare i64 @up_tcp_fd(i64)

declare i64 @up_http_bind(ptr, i64)
declare i64 @up_http_port(i64)
declare i64 @up_http_accept(i64)
declare ptr @up_http_req_method(i64)
declare ptr @up_http_req_path(i64)
declare ptr @up_http_req_body(i64)
declare i64 @up_http_req_status(i64, i64)
declare i64 @up_http_req_header(i64, ptr, ptr)
declare i64 @up_http_req_send(i64, ptr)
declare i64 @up_http_req_send_file(i64, i64)
declare i64 @up_http_get(ptr, i64, ptr)
declare i64 @up_http_post(ptr, i64, ptr, ptr)
declare i64 @up_http_res_status(i64)
declare ptr @up_http_res_body(i64)

declare void @up_print_int(i64)
declare void @up_print_u64(i64)
declare ptr @up_str_from_u64(i64)
declare void @up_print_float(double)
declare void @up_print_bool(i8)
declare void @up_print_byte(i8)
declare void @up_print_str(ptr)
declare void @up_print_nil()
declare void @up_print_handle(i64)
declare void @up_print_space()
declare void @up_print_newline()

declare void @up_exc_save(ptr, ptr)
declare void @up_exc_restore(i64, ptr)
declare void @up_exc_clear()
declare i1 @up_exc_matches_name(ptr)

declare void @up_rand_seed(i64)
declare i64 @up_rand_u64()
declare i64 @up_rand_int(i64, i64)
declare double @up_rand_float()
declare double @up_rand_range_float(double, double)
declare i1 @up_rand_bool()
declare i64 @up_rand_bytes(i64)

declare i64 @up_shm_create(ptr, i64)
declare i64 @up_shm_open(ptr, i64)
declare i1 @up_shm_unlink(ptr)
declare i64 @up_shm_size(i64)
declare i64 @up_shm_write_str(i64, i64, ptr)
declare ptr @up_shm_read_str(i64, i64, i64)
declare void @up_shm_write_int(i64, i64, i64)
declare i64 @up_shm_read_int(i64, i64)
declare i64 @up_shm_atomic_add(i64, i64, i64)
declare void @up_shm_close(i64)

declare i1 @up_io_set_raw_mode(i1)
declare i64 @up_io_read_key()
declare i1 @up_io_stdin_available(i64)
declare void @up_io_set_input_buf(i64)
declare ptr @up_io_read_buffered(i64)
declare i1 @up_io_unread_byte(i64)
declare void @up_io_flush_stdin()
declare void @up_io_color(i64)
declare void @up_io_bg_color(i64)
declare void @up_io_style_reset()
declare i64 @up_io_read_int()
declare double @up_io_read_float()
declare i64 @up_json_from_map(i64, i8)
declare ptr @up_json_stringify_map(i64, i8)
declare i64 @up_list_slice(i64, i64, i64, i32, i32)
declare i64 @up_list_cap(i64, i32, i32)
declare void @up_list_reserve(i64, i64, i32, i32)
declare void @up_list_clear(i64, i32, i32)
declare void @up_list_reverse(i64, i32, i32)
declare ptr @up_list_first_slot(i64, i32, i32)
declare ptr @up_list_last_slot(i64, i32, i32)
declare ptr @up_list_insert_slot(i64, i64, i32, i32)
declare i64 @up_list_remove(i64, i64, i32, i32)
declare i64 @up_list_swap_remove(i64, i64, i32, i32)
declare i64 @up_list_index_of(i64, i64)
declare i1 @up_list_contains(i64, i64)
declare i64 @up_list_clone(i64, i32, i32)
declare i64 @up_list_copy(i64, i64, i32, i32)
declare void @up_list_sort_i64(i64, i32, i32)
declare void @up_list_sort_f64(i64, i32, i32)
declare void @up_list_sort_str(i64, i32, i32)
declare i64 @up_list_min_i64(i64, i32, i32)
declare i64 @up_list_max_i64(i64, i32, i32)
declare double @up_list_min_f64(i64, i32, i32)
declare double @up_list_max_f64(i64, i32, i32)
declare ptr @up_chr(i64)
declare i64 @up_ord(ptr)
declare i64 @up_expect_handle(i64, ptr, i32, i32)
declare ptr @up_expect_str(ptr, ptr, i32, i32)
declare ptr @up_str_trim_start(ptr)
declare ptr @up_str_trim_end(ptr)
declare i64 @up_str_last_index_of(ptr, ptr)
declare ptr @up_str_strip_prefix(ptr, ptr)
declare ptr @up_str_strip_suffix(ptr, ptr)
declare i64 @up_str_lines(ptr)
declare i64 @up_str_chars(ptr)
declare i64 @up_gmap_cap(i64)
declare void @up_gmap_clear(i64)
declare i64 @up_gmap_values(i64, i64)
declare i64 @up_gmap_clone(i64)
declare i64 @up_gmap_get_or(i64, i64, i64)
declare double @up_math_trunc(double)
declare i1 @up_math_isnan(double)
declare i1 @up_math_isinf(double)
declare i1 @up_math_isfinite(double)
declare float @llvm.pow.f32(float, float)
declare float @llvm.floor.f32(float)
`

func sha256Short(s string) string {
	h := sha256.Sum256([]byte(s))
	return hex.EncodeToString(h[:8])
}

// GenerateSplitUnits emits independent content-addressed LLVM 18 IR compilation units
// (1 cached runtime unit + 1 unit per class + 1 unit per function) for partial/incremental compilation.
func GenerateSplitUnits(prog *ast.Program, res *types.CheckResult, opt *optimizer.OptInfo) (*SplitModule, error) {
	if opt == nil {
		opt = optimizer.Optimize(prog, res)
	}

	// 1. Exported runtime IR unit (compiled once & cached across all builds!)
	rtIR := strings.ReplaceAll(runtimeLLVMIR+systemsLLVMIR+accelLLVMIR+stdlibLLVMIR+gmapLLVMIR+jsonRegexLLVMIR+corelibLLVMIR+iotimeLLVMIR+bytesBitsCryptoLLVMIR+schedPoolWatchLLVMIR+shmRandomIoLLVMIR+termLLVMIR, "define internal ", "define ") + upTBAAMetadata
	rtUnit := CompilationUnit{
		Name: "up_runtime",
		Hash: sha256Short(rtIR),
		IR:   "; up runtime unit (LLVM 18 IR)\n" + rtIR,
	}

	// Build shared struct defs + external declarations for all functions and class constructors
	var sharedHeader strings.Builder
	sharedHeader.WriteString(runtimeExternalDecls)
	sharedHeader.WriteString("\n; === Shared class layouts ===\n")
	for _, cls := range res.ClassOrder {
		if len(cls.Fields) == 0 {
			fmt.Fprintf(&sharedHeader, "%%struct.%s = type { i8 }\n", cls.Name)
		} else {
			var ftypes []string
			for _, f := range cls.Fields {
				ftypes = append(ftypes, llvmStorageType(f.Type))
			}
			fmt.Fprintf(&sharedHeader, "%%struct.%s = type { %s }\n", cls.Name, strings.Join(ftypes, ", "))
		}
	}

	allFuncDecls := func(excludeMangled string, excludeCtorClass string) string {
		var sb strings.Builder
		sb.WriteString(sharedHeader.String())
		sb.WriteString("\n")
		for _, cf := range res.FuncOrder {
			if cf.MangledName == excludeMangled {
				continue
			}
			var ps []string
			if cf.ReceiverType != nil {
				ps = append(ps, llvmType(cf.ReceiverType))
			}
			for _, p := range cf.Params {
				ps = append(ps, llvmType(p.Type))
			}
			fmt.Fprintf(&sb, "declare %s @up_%s(%s)\n", llvmType(cf.ReturnType), cf.MangledName, strings.Join(ps, ", "))
		}
		for _, cls := range res.ClassOrder {
			if cls.Name == excludeCtorClass {
				continue
			}
			if len(cls.InitOverloads) > 0 {
				for idx, initFn := range cls.InitOverloads {
					var ps []string
					for _, p := range initFn.Params {
						ps = append(ps, llvmType(p.Type))
					}
					ctorSym := "up_ctor_" + cls.Name
					if idx > 0 {
						ctorSym = "up_ctor_" + initFn.MangledName
					}
					fmt.Fprintf(&sb, "declare i64 @%s(%s)\n", ctorSym, strings.Join(ps, ", "))
				}
			} else if cls.InitFunc != nil {
				var ps []string
				for _, p := range cls.InitFunc.Params {
					ps = append(ps, llvmType(p.Type))
				}
				fmt.Fprintf(&sb, "declare i64 @up_ctor_%s(%s)\n", cls.Name, strings.Join(ps, ", "))
			} else {
				allDef := true
				for _, f := range cls.Fields {
					if f.Default == nil {
						allDef = false
						break
					}
				}
				if allDef {
					fmt.Fprintf(&sb, "declare i64 @up_ctor0_%s()\n", cls.Name)
				}
				if len(cls.Fields) > 0 {
					var ps []string
					for _, f := range cls.Fields {
						ps = append(ps, llvmType(f.Type))
					}
					fmt.Fprintf(&sb, "declare i64 @up_ctor_%s(%s)\n", cls.Name, strings.Join(ps, ", "))
				}
			}
		}
		sb.WriteString("\n")
		return sb.String()
	}

	var units []CompilationUnit

	// 2. One unit per class (visitor + constructors)
	for _, cls := range res.ClassOrder {
		g := &LLVMGenerator{
			prog:       prog,
			res:        res,
			opt:        opt,
			strPool:    make(map[string]string),
			taskThunks: make(map[string]*taskThunkSpec),
			sideThunks: make(map[string]*sideThunkSpec),
			typeMetas:  make(map[string]string),
		}
		g.emitClassVisitor(cls)
		g.emitClassConstructor(cls)
		body := strings.ReplaceAll(g.funcs.String(), "define internal ", "define ")
		ir := allFuncDecls("", cls.Name) + g.globals.String() + "\n" + body + upTBAAMetadata
		units = append(units, CompilationUnit{
			Name: "class_" + cls.Name,
			Hash: sha256Short(ir),
			IR:   ir,
		})
	}

	// 3. One unit per function (methods, receivers, top-level, specializations)
	for _, cf := range res.FuncOrder {
		g := &LLVMGenerator{
			prog:       prog,
			res:        res,
			opt:        opt,
			strPool:    make(map[string]string),
			taskThunks: make(map[string]*taskThunkSpec),
			sideThunks: make(map[string]*sideThunkSpec),
			typeMetas:  make(map[string]string),
		}
		g.emitFunc(cf)
		if cf.MangledName == "user_main" {
			g.emitEntryMain(cf)
		}
		body := strings.ReplaceAll(g.funcs.String(), "define internal ", "define ")
		meta := ""
		if g.hasSimdLoopMeta {
			meta = "\n!1 = distinct !{!1, !2, !3}\n!2 = !{!\"llvm.loop.vectorize.enable\", i1 true}\n!3 = !{!\"llvm.loop.interleave.count\", i32 4}\n"
		}
		meta += upTBAAMetadata
		ir := allFuncDecls(cf.MangledName, "") + g.globals.String() + "\n" + g.taskDefs.String() + body + meta
		units = append(units, CompilationUnit{
			Name: "unit_" + cf.MangledName,
			Hash: sha256Short(ir),
			IR:   ir,
		})
	}

	return &SplitModule{
		RuntimeUnit: rtUnit,
		Units:       units,
	}, nil
}
