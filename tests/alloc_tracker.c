#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

extern void *__real_malloc(size_t size);
extern void *__real_calloc(size_t nmemb, size_t size);
extern void *__real_realloc(void *ptr, size_t size);
extern void __real_free(void *ptr);

typedef struct {
    uintptr_t key; /* 0 = empty, 1 = tombstone */
    size_t size;
} AllocEnt;

static pthread_mutex_t g_mu = PTHREAD_MUTEX_INITIALIZER;
static __thread int g_in_tracker = 0;
static AllocEnt *g_tab = NULL;
static size_t g_cap = 0;
static size_t g_used = 0;
static size_t g_live_allocs = 0;
static size_t g_live_bytes = 0;
static size_t g_peak_bytes = 0;
static size_t g_total_allocs = 0;
static size_t g_total_frees = 0;
static size_t g_bad_frees = 0;

static size_t hash_ptr(uintptr_t k) {
    k ^= k >> 33;
    k *= 0xff51afd7ed558ccdULL;
    k ^= k >> 33;
    return (size_t)k;
}

static void tab_rehash(size_t ncap) {
    AllocEnt *nt = (AllocEnt *)__real_calloc(ncap, sizeof(AllocEnt));
    if (!nt) return;
    size_t mask = ncap - 1;
    size_t used = 0;
    for (size_t i = 0; i < g_cap; i++) {
        uintptr_t k = g_tab[i].key;
        if (k > 1) {
            size_t idx = hash_ptr(k) & mask;
            while (nt[idx].key != 0) idx = (idx + 1) & mask;
            nt[idx].key = k;
            nt[idx].size = g_tab[i].size;
            used++;
        }
    }
    __real_free(g_tab);
    g_tab = nt;
    g_cap = ncap;
    g_used = used;
}

static void tab_put(void *p, size_t sz) {
    if (!p) return;
    if (g_cap == 0) tab_rehash(4096);
    else if ((g_used + 1) * 10 >= g_cap * 7) {
        size_t ncap = (g_live_allocs * 2 < g_cap) ? g_cap : (g_cap * 2);
        tab_rehash(ncap);
    }
    uintptr_t k = (uintptr_t)p;
    size_t mask = g_cap - 1;
    size_t idx = hash_ptr(k) & mask;
    size_t tomb = (size_t)-1;
    while (g_tab[idx].key != 0) {
        if (g_tab[idx].key == k) {
            g_live_bytes -= g_tab[idx].size;
            g_tab[idx].size = sz;
            g_live_bytes += sz;
            if (g_live_bytes > g_peak_bytes) g_peak_bytes = g_live_bytes;
            return;
        }
        if (g_tab[idx].key == 1 && tomb == (size_t)-1) tomb = idx;
        idx = (idx + 1) & mask;
    }
    size_t dst = (tomb != (size_t)-1) ? tomb : idx;
    if (tomb == (size_t)-1) g_used++;
    g_tab[dst].key = k;
    g_tab[dst].size = sz;
    g_live_allocs++;
    g_total_allocs++;
    g_live_bytes += sz;
    if (g_live_bytes > g_peak_bytes) g_peak_bytes = g_live_bytes;
}

static int tab_del(void *p) {
    if (!p || g_cap == 0) return 0;
    uintptr_t k = (uintptr_t)p;
    size_t mask = g_cap - 1;
    size_t idx = hash_ptr(k) & mask;
    while (g_tab[idx].key != 0) {
        if (g_tab[idx].key == k) {
            g_live_bytes -= g_tab[idx].size;
            g_live_allocs--;
            g_total_frees++;
            g_tab[idx].key = 1;
            g_tab[idx].size = 0;
            return 1;
        }
        idx = (idx + 1) & mask;
    }
    return 0;
}

void *__wrap_malloc(size_t size) {
    if (g_in_tracker) return __real_malloc(size);
    g_in_tracker++;
    void *p = __real_malloc(size);
    if (p) {
        pthread_mutex_lock(&g_mu);
        tab_put(p, size);
        pthread_mutex_unlock(&g_mu);
    }
    g_in_tracker--;
    return p;
}

void *__wrap_calloc(size_t nmemb, size_t size) {
    if (g_in_tracker) return __real_calloc(nmemb, size);
    g_in_tracker++;
    void *p = __real_calloc(nmemb, size);
    if (p) {
        pthread_mutex_lock(&g_mu);
        tab_put(p, nmemb * size);
        pthread_mutex_unlock(&g_mu);
    }
    g_in_tracker--;
    return p;
}

void *__wrap_realloc(void *ptr, size_t size) {
    if (g_in_tracker) return __real_realloc(ptr, size);
    if (!ptr) return __wrap_malloc(size);
    g_in_tracker++;
    if (size == 0) {
        pthread_mutex_lock(&g_mu);
        tab_del(ptr);
        pthread_mutex_unlock(&g_mu);
        __real_free(ptr);
        g_in_tracker--;
        return NULL;
    }
    void *p = __real_realloc(ptr, size);
    if (p) {
        pthread_mutex_lock(&g_mu);
        tab_del(ptr);
        tab_put(p, size);
        pthread_mutex_unlock(&g_mu);
    }
    g_in_tracker--;
    return p;
}

void __wrap_free(void *ptr) {
    if (!ptr) return;
    if (g_in_tracker) {
        __real_free(ptr);
        return;
    }
    g_in_tracker++;
    pthread_mutex_lock(&g_mu);
    if (!tab_del(ptr)) {
        g_bad_frees++;
    }
    pthread_mutex_unlock(&g_mu);
    __real_free(ptr);
    g_in_tracker--;
}

__attribute__((destructor))
static void up_alloc_tracker_report(void) {
    g_in_tracker++;
    const char *strict = getenv("UP_LEAK_STRICT");
    const char *quiet = getenv("UP_LEAK_QUIET");
    const char *dump = getenv("UP_LEAK_DUMP");
    if (!quiet || g_live_allocs > 0 || g_live_bytes > 0 || g_bad_frees > 0) {
        fprintf(stderr,
                "ALLOC_TRACKER: total_allocs=%zu total_frees=%zu live_allocs=%zu leaked_bytes=%zu peak_bytes=%zu bad_frees=%zu\n",
                g_total_allocs, g_total_frees, g_live_allocs, g_live_bytes, g_peak_bytes, g_bad_frees);
    }
    if (dump && strcmp(dump, "1") == 0 && g_live_allocs > 0) {
        size_t shown = 0;
        for (size_t i = 0; i < g_cap && shown < 40; i++) {
            if (g_tab[i].key > 1) {
                fprintf(stderr, "  LEAK[%zu]: ptr=0x%zx size=%zu\n", shown, (size_t)g_tab[i].key, g_tab[i].size);
                shown++;
            }
        }
    }
    if (strict && strcmp(strict, "1") == 0 && (g_live_allocs > 0 || g_live_bytes > 0 || g_bad_frees > 0)) {
        _exit(99);
    }
}
