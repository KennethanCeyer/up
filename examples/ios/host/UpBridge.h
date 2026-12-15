#ifndef UP_IOS_BRIDGE_H
#define UP_IOS_BRIDGE_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// Zero-leak C-ABI bridge exported by `up build --target aarch64-apple-ios` (runtime/ios_bridge.ll).
// Returned UTF-8 JSON strings are heap-owned by the caller and must be released via up_ios_free_str().
char *up_ios_init(void);
char *up_ios_render(void);
char *up_ios_dispatch(const char *action, const char *payload);
int64_t up_ios_mem_live(void);
void up_ios_free_str(char *ptr);

#ifdef __cplusplus
}
#endif

#endif // UP_IOS_BRIDGE_H
