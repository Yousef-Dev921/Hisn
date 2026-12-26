// HisnFix: patches published vulnerabilities in Apple's libraries, one file per patch (fix_*.c).
//
// It is loaded into every process that loads tweaks and the Security framework. A fix is installed only when the
// vulnerable library is loaded and the process needs the patch, so most processes get one or two hooks or none.
#include "fix.h"
#include "../shared/hisn_policy.h"
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <dispatch/dispatch.h>
#include <dlfcn.h>
#include <limits.h>
#include <os/lock.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/sysctl.h>
#include <time.h>
#if __has_feature(ptrauth_calls)
#include <ptrauth.h>
#define SIGN(p) ptrauth_sign_unauthenticated((p), ptrauth_key_function_pointer, 0)
#else
#define SIGN(p) (p)
#endif

static const char *const kVersions[][2] = {
#define X(id, name, key, mitigation, first, cve, since, fixed, program) {since, fixed},
    HISN_FIX_LIST(X)
#undef X
};
enum { UNCONCERNED = 2, WAITING = 3, STARTED = 4 };   // next to 1 (in place), 0 (turned off) and -1 (could not be installed)

static const char *const kNames[] = {
#define X(id, name, key, mitigation, first, cve, since, fixed, program) name,
    HISN_FIX_LIST(X)
#undef X
};
static const hisn_fix *const kFixes[] = {
#define X(id, name, key, mitigation, first, cve, since, fixed, program) &hisn_fix_##id,
    HISN_FIX_LIST(X)
#undef X
};

// Read from outside by `hisnctl verify`, for example "HISNFIX1:tls=1,0;glyph=wait,0;us=40". After the comma: rejected items.
// Fixes that do not concern the process, or that this iOS version already has from Apple, are left out.
__attribute__((used, visibility("default"))) volatile char hisn_fix_state[HISN_FIX_STATE] = "HISNFIX1:";

static _Atomic int state[HISN_FIX_COUNT];
static atomic_uint refused[HISN_FIX_COUNT];
static _Atomic uint64_t spent;   // nanoseconds used in this process, mostly at start-up
static atomic_int waiting;
static os_unfair_lock writing = OS_UNFAIR_LOCK_INIT;

const char *hisn_fix_program(void) {
    const char *p = getprogname();
    return p ? p : "";
}

bool hisn_fix_in_bundle(void) {
    char path[PATH_MAX];
    uint32_t size = sizeof path;
    if (_NSGetExecutablePath(path, &size)) return true;
    return strstr(path, ".app/") || strstr(path, ".appex/") || strstr(path, ".xpc/");
}

void *hisn_fix_symbol(hisn_sym s) {   // WebKit's helpers only; three fixes share one reading of the file
    static hisn_symbols all;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ hisn_symcache_load(&all); });
    return all.fn[s] ? SIGN(all.fn[s]) : NULL;
}

static void publish(void) {
    char t[sizeof hisn_fix_state];
    os_unfair_lock_lock(&writing);   // before reading the numbers, so that an older text never replaces a newer one
    int n = snprintf(t, sizeof t, "HISNFIX1:");
    for (int i = 0; i < HISN_FIX_COUNT; i++) {
        int s = state[i];
        if (s == UNCONCERNED || n >= (int)sizeof t) continue;
        n += s == WAITING || s == STARTED ? snprintf(t + n, sizeof t - (size_t)n, "%s=wait,0;", kNames[i]) : snprintf(t + n, sizeof t - (size_t)n, "%s=%d,%u;", kNames[i], s, refused[i]);
    }
    if (n < (int)sizeof t) snprintf(t + n, sizeof t - (size_t)n, "us=%llu", spent / 1000);
    memcpy((char *)hisn_fix_state, t, sizeof t);
    os_unfair_lock_unlock(&writing);
}

void hisn_fix_refused(hisn_fix_id id) { atomic_fetch_add(&refused[id], 1); publish(); }

static bool ends_with(const char *s, const char *end) {
    size_t a = strlen(s), b = strlen(end);
    return a >= b && memcmp(s + a - b, end, b) == 0;
}

static const char *own_name(const struct mach_header *mh) {
    const struct mach_header_64 *h = (const struct mach_header_64 *)mh;
    if (!h || h->magic != MH_MAGIC_64 || (h->filetype != MH_DYLIB && h->filetype != MH_BUNDLE)) return NULL;
    const struct load_command *lc = (const struct load_command *)(h + 1);
    for (uint32_t i = 0; i < h->ncmds; i++, lc = (const struct load_command *)((const char *)lc + lc->cmdsize))
        if (lc->cmd == LC_ID_DYLIB) return (const char *)lc + ((const struct dylib_command *)lc)->dylib.name.offset;
    Dl_info d; // a plug-in may have no name of its own; then its path counts
    return dladdr(h, &d) ? d.dli_fname : NULL;
}

static void install(int i, int tries, bool later) {
    uint64_t t0 = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    bool done = kFixes[i]->install();
    if (!later) spent += clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - t0;   // a later try does not delay the start
    if (!done && tries) {
        // The system announces a new library before the Objective-C runtime knows its classes. That takes less than a
        // millisecond, so ask again after 1, 4, 16, 64 and 256 ms, then give up and say so.
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)NSEC_PER_MSEC << (2 * (5 - tries))), dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{ install(i, tries - 1, true); });
        return;
    }
    state[i] = done ? 1 : -1;
    publish();
}

// Called for every library that is already there and for every one that comes later.
static void library_added(const struct mach_header *mh, intptr_t slide) {
    (void)slide;
    if (!waiting) return;
    const char *name = own_name(mh);
    if (!name) return;
    for (int i = 0; i < HISN_FIX_COUNT; i++) {
        if (state[i] != WAITING || !ends_with(name, kFixes[i]->library)) continue;
        int expected = WAITING;
        if (!atomic_compare_exchange_strong(&state[i], &expected, STARTED)) continue;   // another thread was first
        waiting--;
        install(i, kFixes[i]->classes ? 5 : 0, false);
    }
}

__attribute__((constructor)) static void hisn_fix_init(void) {
    uint64_t t0 = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    hisn_policy p;
    bool on = hisn_policy_load(&p);
    char os[32] = "";
    size_t size = sizeof os - 1;
    sysctlbyname("kern.osproductversion", os, &size, NULL, 0);
#ifdef HISN_TEST_OS   // to test a patch on a version that Apple has already fixed
    strlcpy(os, HISN_TEST_OS, sizeof os);
#endif
    int left = 0;
    for (int i = 0; i < HISN_FIX_COUNT; i++) {
        bool here = (!kFixes[i]->here || kFixes[i]->here()) && hisn_fix_needed(kVersions[i][0], kVersions[i][1], os);
        state[i] = !here ? UNCONCERNED : on && p.fix[i] ? WAITING : 0;
        left += state[i] == WAITING;
    }
    waiting = left;
    spent = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - t0;
    if (left) _dyld_register_func_for_add_image(library_added);
    publish();
}
