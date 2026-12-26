// fixes/HisnFix.c with stand-ins for the repairs: when each one is installed, and that hisn_fix_state says what happened.
#include "phone.h"
#include "../../fixes/fix.h"
#include <mach-o/dyld.h>
#include <unistd.h>

bool hisn_symcache_load(hisn_symbols *s) { memset(s, 0, sizeof *s); s->fn[0] = (void *)0x1000; return true; }

// What each stand-in answers: how often it says no first (-1: always), and whether this process is concerned.
static struct { int no; bool elsewhere; _Atomic int tries; } plan[HISN_FIX_COUNT];
static bool ask(int i) { int n = plan[i].tries++; return plan[i].no >= 0 && n >= plan[i].no; }
#define LIB   "/usr/lib/libSystem.B.dylib"
#define LATER "/usr/lib/libobjc.A.dylib"
#define X(id, name, key, mitigation, first, cve, since, fixed, program) \
    static bool install_##id(void) { return ask(HISN_FIX_##id); } static bool here_##id(void) { return !plan[HISN_FIX_##id].elsewhere; } \
    const hisn_fix hisn_fix_##id = { HISN_FIX_##id == HISN_FIX_GLYPH ? LATER : LIB, here_##id, install_##id, HISN_FIX_##id == HISN_FIX_USB };
HISN_FIX_LIST(X)
#undef X

static void (*added)(const struct mach_header *, intptr_t);
static void t_register(void (*f)(const struct mach_header *, intptr_t)) { added = f; }
#define _dyld_register_func_for_add_image t_register
static const char *version = "16.5";   // of iOS
#define HISN_TEST_OS version
#include "../../fixes/HisnFix.c"

static void loaded(const char *name) {   // a library appears; nobody is told unless hisn_fix_init() asked for it
    for (uint32_t i = 0; i < _dyld_image_count(); i++) if (ends_with(_dyld_get_image_name(i), name)) { if (added) added(_dyld_get_image_header(i), 0); return; }
    CHECK(!"the library is there");
}
static const char *said(void) {   // the state text without the time at its end
    static char t[HISN_FIX_STATE];
    memcpy(t, (const char *)hisn_fix_state, sizeof t);
    char *us = strstr(t, "us=");
    CHECK(!strncmp(t, "HISNFIX1:", 9) && us && us[3] && strspn(us + 3, "0123456789") == strlen(us + 3));
    if (us) *us = 0;
    return t + 9;
}
static void start(int level) {   // a new process: only four repairs concern it, to keep the texts short
    for (int i = 0; i < HISN_FIX_COUNT; i++) { plan[i].no = 0; plan[i].tries = 0; plan[i].elsewhere = i != HISN_FIX_TLS && i != HISN_FIX_BROTLI && i != HISN_FIX_GLYPH && i != HISN_FIX_USB; refused[i] = 0; }
    hisn_policy_defaults(&given, level);
    version = "16.5"; added = NULL;
}
static void settle(void) { for (int i = 0; i < 300 && strstr(said(), "usb=wait"); i++) usleep(10000); }

int main(void) {
    start(1); hisn_fix_init();
    SAME(said(), "tls=wait,0;brotli=wait,0;glyph=wait,0;usb=wait,0;");
    loaded(LIB); SAME(said(), "tls=1,0;brotli=1,0;glyph=wait,0;usb=1,0;");
    loaded(LIB); CHECK(plan[HISN_FIX_TLS].tries == 1);   // installed once
    loaded(LATER); SAME(said(), "tls=1,0;brotli=1,0;glyph=1,0;usb=1,0;");
    hisn_fix_refused(HISN_FIX_TLS); hisn_fix_refused(HISN_FIX_TLS); hisn_fix_refused(HISN_FIX_GLYPH);
    SAME(said(), "tls=1,2;brotli=1,0;glyph=1,1;usb=1,0;");
    // one that does not find its place says so, and does not stop the others
    start(1); plan[HISN_FIX_TLS].no = -1; hisn_fix_init(); loaded(LIB);
    SAME(said(), "tls=-1,0;brotli=1,0;glyph=wait,0;usb=1,0;"); CHECK(plan[HISN_FIX_TLS].tries == 1);
    // Objective-C classes can be a moment late: asked again, and after about a third of a second it is a failure
    start(1); plan[HISN_FIX_USB].no = 2; hisn_fix_init(); loaded(LIB);
    SAME(said(), "tls=1,0;brotli=1,0;glyph=wait,0;usb=wait,0;");
    settle(); SAME(said(), "tls=1,0;brotli=1,0;glyph=wait,0;usb=1,0;"); CHECK(plan[HISN_FIX_USB].tries == 3);
    start(1); plan[HISN_FIX_USB].no = -1; hisn_fix_init(); loaded(LIB);
    settle(); SAME(said(), "tls=1,0;brotli=1,0;glyph=wait,0;usb=-1,0;"); CHECK(plan[HISN_FIX_USB].tries == 6);
    // turned off: one of them, then all by Settings or the kill switch
    start(1); given.fix[HISN_FIX_TLS] = false; hisn_fix_init(); loaded(LIB);
    SAME(said(), "tls=0,0;brotli=1,0;glyph=wait,0;usb=1,0;"); CHECK(!plan[HISN_FIX_TLS].tries);
    start(1); given.enabled = false; hisn_fix_init(); loaded(LIB);
    SAME(said(), "tls=0,0;brotli=0,0;glyph=0,0;usb=0,0;"); CHECK(!added && !plan[HISN_FIX_TLS].tries && !plan[HISN_FIX_BROTLI].tries);
    // Apple has fixed it in this version, or the process is another one
    start(1); version = "18.7.13"; hisn_fix_init(); loaded(LIB); SAME(said(), "brotli=1,0;");
    start(1); version = "27.3.1"; hisn_fix_init(); loaded(LIB); SAME(said(), ""); CHECK(!added && !plan[HISN_FIX_TLS].tries);
    // the longest text fits
    start(4); version = "15.0"; for (int i = 0; i < HISN_FIX_COUNT; i++) { plan[i].elsewhere = false; plan[i].no = -1; }
    for (int i = 0; i < HISN_FIX_COUNT; i++) given.fix[i] = true;
    hisn_fix_init(); loaded(LIB); loaded(LATER); settle();
    for (int i = 0; i < HISN_FIX_COUNT; i++) refused[i] = 4294967294u;
    hisn_fix_refused(0); CHECK(strstr(said(), "tls=-1,4294967295;") && strstr(said(), "restore=-1,4294967294;"));
    CHECK(hisn_fix_symbol(0) && !hisn_fix_symbol(1) && !hisn_fix_in_bundle());
    return finish("repairs in a process");
}
