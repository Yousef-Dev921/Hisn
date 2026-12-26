// CVE-2022-22620: a page could free the state object of its history while WebKit was still using it (up to iOS 15.3).
//
// FrameLoader::loadInSameDocument got the object as a plain pointer. Apple's fix in 15.3.1 counts it as in use for the
// duration of the call. This does the same: the object starts with its reference count (WTF::ThreadSafeRefCounted).
// Fixed versions have this function under another name, so it cannot be changed there by mistake.
#include "fix.h"
#include <stdatomic.h>
#include <string.h>
#include <substrate.h>

typedef _Atomic(unsigned) count;
static void (*orig)(void *loader, const void *url, count *state, bool is_new);

static void load_in_same_document(void *loader, const void *url, count *state, bool is_new) {
    if (state) atomic_fetch_add(state, 1);
    orig(loader, url, state, is_new);
    if (!state) return;
    // If everyone else has let go of it, the object would have to be destroyed here. It is left alone instead: a few
    // bytes until the page closes.
    unsigned now = atomic_load(state);
    while (now > 1 && !atomic_compare_exchange_weak(state, &now, now - 1)) {}
    if (now <= 1) hisn_fix_refused(HISN_FIX_HISTORY);
}

static bool here(void) { return strncmp(hisn_fix_program(), "com.apple.WebKit.WebContent", 27) == 0; }

static bool install(void) {
    void *f = hisn_fix_symbol(HISN_SYM_SAME_DOCUMENT);
    if (f) MSHookFunction(f, (void *)load_in_same_document, (void **)&orig);
    return orig != NULL;
}

const hisn_fix hisn_fix_HISTORY = {"/WebCore.framework/WebCore", here, install, false};
