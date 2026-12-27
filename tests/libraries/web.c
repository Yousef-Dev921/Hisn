// web/HisnWeb.c with stand-ins for WebKit's functions: what each level turns off, and that hisn_web_state says only what is true.
#include "phone.h"
#include "../../shared/hisn_symcache.h"
#include "../../shared/hisn_imageio.h"

hisn_imageio_state hisn_imageio;
static bool jp2;
void hisn_imageio_protect(const hisn_policy *p, bool allow_jp2) { hisn_imageio.types = p->media_types; hisn_imageio.hooks = p->media_verify ? 7 : 0; jp2 = allow_jp2; }

// WebKit's store of settings: one bit for each that was turned off
static unsigned off, off_at_copy;
static int copies;
#define KEYS(K) K(4) K(5) K(6) K(7) K(8) K(9) K(10) K(11) K(12) K(13) K(14) K(15) K(16) K(17) K(18) K(19)
static const int number[HISN_SYM_COUNT];
#define K(n) static const void *key##n(void) { return &number[n]; }
KEYS(K)
#undef K
_Static_assert(HISN_SYM_KEY_WEBGL == 4 && HISN_SYM_KEY_EXTRA_LAST == 19, "KEYS has every setting");
static bool t_set(void *store, const void *key, bool value) { CHECK(store == &off && !value); off |= 1u << ((const int *)key - number); return true; }
static void t_settings(void *store, void *settings) { CHECK(store == &off && settings == &copies); off_at_copy = off; copies++; }
static void t_globals(void *store) { CHECK(store == &off); off_at_copy = off; copies++; }
static void t_page(void *page, void *store) { CHECK(page == &copies && store == &off); off_at_copy = off; copies++; }
static hisn_symbols there;
static bool have_symbols;
bool hisn_symcache_load(hisn_symbols *s) { *s = there; return have_symbols; }

static int sandbox_says, sandbox_asked, pdf_off;
static int t_sandbox(const char *flag, audit_token_t t) { (void)t; CHECK(!strcmp(flag, "BlockIOKitInWebContentSandbox")); sandbox_asked++; return sandbox_says; }
static void t_pdf(void) { pdf_off++; }
static int t_types(CFArrayRef a) { (void)a; return -1; }
static CFArrayRef t_fonts(CFDataRef d) { (void)d; return (CFArrayRef)kCFBooleanTrue; }   // CoreText: makes a font of the bytes
#include "../../web/HisnWeb.c"

static const answer all[] = {{"sandbox_enable_state_flag", (void *)t_sandbox}, {"CGEnterLockdownModeForPDF", (void *)t_pdf}, {"CGImageSourceSetAllowableTypes", (void *)t_types}, {"CTFontManagerCreateFontDescriptorsFromData", (void *)t_fonts}, {0}},
                    none[] = {{"sandbox_enable_state_flag", NULL}, {"CGEnterLockdownModeForPDF", NULL}, {"CGImageSourceSetAllowableTypes", NULL}, {"CTFontManagerCreateFontDescriptorsFromData", NULL}, {0}};
static const char *const env[] = {"JSC_useJIT", "JSC_useWasm", "JSC_allowDoubleShape", "JSC_useDFGJIT", "JSC_useFTLJIT", "JSC_useOMGJIT", "JSC_webAssemblyBBQAirModeThreshold"};

// the names of the web processes: the second kind is the one of Lockdown Mode
#define PLAIN "com.apple.WebKit.WebContent"
#define LOCKDOWN PLAIN ".CaptivePortal"
static void start(double version, int level) {   // a new web process
    setprogname(PLAIN); ios = version; answers = all; hook_count = 0; hooks_fail_from = 99; sandbox_says = 1; sandbox_asked = pdf_off = copies = 0; off = off_at_copy = 0; have_symbols = true;
    hisn_policy_defaults(&given, level); given.from_file = true;
    off_count = 0; hooked = false; orig_settings = NULL; orig_globals = NULL; orig_page = NULL; memset(orig_xslt, 0, sizeof orig_xslt);
    strlcpy((char *)hisn_web_state, "HISNWEB1:", sizeof hisn_web_state);
    for (size_t i = 0; i < sizeof env / sizeof *env; i++) unsetenv(env[i]);
}
static const char *said(void) {   // the state text without the time at its end
    static char t[sizeof hisn_web_state];
    memcpy(t, (const char *)hisn_web_state, sizeof t);
    char *us = strstr(t, ";us=");
    CHECK(!strncmp(t, "HISNWEB1:", 9));
    if (us) *us = 0;
    return t + 9;
}
// the font maker after a start in the process `name`: what hisn_web_state says, or "" when it is left alone
static const char *fonts(double version, int level, const char *name) {
    start(version, level); setprogname(name); hisn_web_init();
    CFArrayRef (*f)(CFDataRef) = (CFArrayRef (*)(CFDataRef))replaced((void *)t_fonts);
    const char *s = said(), *at = strstr(s, ";fonts=");
    CHECK(!f || !f(NULL));   // where it is taken over, no font comes out of any bytes
    CHECK(!!f == (at && !strncmp(at, ";fonts=off", 10)));
    return at ? (strncmp(at, ";fonts=off", 10) ? "UNAVAILABLE" : "off") : "";
}
static unsigned bits(int from, int to) { unsigned b = 0; for (int i = from; i <= to; i++) b |= 1u << i; return b; }
static unsigned page(void) {   // WebKit copies its settings for a page, then for a worker: what is off in both
    void (*settings)(void *, void *) = (void (*)(void *, void *))replaced(there.fn[HISN_SYM_UPDATE_SETTINGS]);
    void (*globals)(void *) = (void (*)(void *))replaced(there.fn[HISN_SYM_UPDATE_GLOBALS]);
    void (*old)(void *, void *) = (void (*)(void *, void *))replaced(there.fn[HISN_SYM_UPDATE_PREFERENCES]);
    unsigned a = 0, b = 0;
    if (settings) { off = 0; settings(&off, &copies); a = off_at_copy; }
    if (old) { off = 0; old(&copies, &off); a = off_at_copy; }
    if (globals) { off = 0; globals(&off); b = off_at_copy; }
    CHECK(copies == !!(settings || old) + !!globals && a == b);   // Apple's own function always runs, afterwards
    return a;
}
static bool is(const char *name, const char *want) { const char *v = getenv(name); return want ? v && !strcmp(v, want) : !v; }

int main(void) {
    const unsigned gl = 1u << HISN_SYM_KEY_WEBGL | 1u << HISN_SYM_KEY_WEBGL2, audio = 1u << HISN_SYM_KEY_WEBAUDIO, extras = bits(HISN_SYM_KEY_EXTRA_FIRST, HISN_SYM_KEY_EXTRA_LAST),
        calls = 1u << HISN_SYM_KEY_WEBRTC, maths = 1u << HISN_SYM_KEY_MATHML, shared = 1u << HISN_SYM_KEY_SHARED_WORKER, gpu = 1u << HISN_SYM_KEY_WEBGPU;
#define K(n) there.fn[n] = (void *)key##n;
    KEYS(K)
#undef K
    there.fn[HISN_SYM_SET_BOOL] = (void *)t_set; there.fn[HISN_SYM_UPDATE_SETTINGS] = (void *)t_settings; there.fn[HISN_SYM_UPDATE_GLOBALS] = (void *)t_globals;
    const hisn_symbols newer = there;             // iOS 17: WebGPU's switch has the name that Hisn looks for
    there.fn[HISN_SYM_KEY_WEBGPU] = NULL;
    const hisn_symbols usual = there;

    start(16.5, 1); hisn_web_init();
    SAME(said(), "jit=baseline;features=ok;off=0;extras=0;pdf=off;iokit=denied;xslt=off;types=1;hooks=7;policy=file");
    CHECK(!page() && pdf_off == 1 && sandbox_asked == 1 && jp2);
    CHECK(is("JSC_useDFGJIT", "false") && is("JSC_useFTLJIT", "false") && is("JSC_useOMGJIT", "false") && is("JSC_webAssemblyBBQAirModeThreshold", "0") && is("JSC_useJIT", NULL) && is("JSC_useWasm", NULL));
    // no stylesheet can be compiled, whichever way it comes
    void *lib = dlopen("/usr/lib/libxslt.1.dylib", RTLD_LAZY);
    const char *const compile[] = {"xsltParseStylesheetDoc", "xsltLoadStylesheetPI", "xsltParseStylesheetImportedDoc"};
    for (int i = 0; i < 3; i++) {
        void *(*f)(void *, void *) = (void *(*)(void *, void *))replaced(dlsym(lib, compile[i]));
        CHECK(f && !f(&off, NULL));
    }
    int (*types)(CFArrayRef) = (int (*)(CFArrayRef))replaced((void *)t_types); CHECK(types && !types(NULL));   // WebKit's own list, set after ours

    start(16.5, 2); hisn_web_init();
    SAME(said(), "jit=baseline;features=ok;off=3;extras=9;pdf=off;iokit=denied;xslt=off;types=1;hooks=7;policy=file"); CHECK(page() == (gl | audio | extras) && jp2);
    start(16.5, 3); hisn_web_init();
    SAME(said(), "jit=off;features=ok;off=3;extras=9;pdf=off;iokit=denied;xslt=off;types=1;hooks=7;policy=file"); CHECK(page() == (gl | audio | extras) && !jp2);
    CHECK(is("JSC_useJIT", "false") && is("JSC_useWasm", "false") && is("JSC_allowDoubleShape", "false"));
    start(16.5, 4); hisn_web_init();
    SAME(said(), "jit=off;features=ok;off=5;extras=9;shared=off;pdf=off;iokit=denied;xslt=off;types=1;hooks=7;policy=file"); CHECK(page() == (gl | audio | extras | calls | maths | shared));
    // single settings, and what is left out is not claimed
    start(16.5, 1); given.web_jit = HISN_JIT_FULL; given.web_webrtc = given.media_types = given.media_verify = given.web_sandbox = false; given.web_xslt = true; hisn_web_init();
    SAME(said(), "jit=full;features=ok;off=1;extras=0;types=0;hooks=0;policy=file"); CHECK(page() == calls && !pdf_off && !sandbox_asked && !replaced(dlsym(lib, compile[0])));
    for (size_t i = 0; i < sizeof env / sizeof *env; i++) CHECK(is(env[i], NULL));
    start(16.5, 4); given.enabled = false; hisn_web_init(); SAME(said(), "off"); CHECK(!hook_count && !pdf_off && !sandbox_asked);

    // other versions of iOS
    there = newer;
    start(17.0, 2); hisn_web_init(); CHECK(strstr(said(), ";off=4;extras=9;pdf=off;iokit=system;") && !sandbox_asked && page() == (gl | gpu | audio | extras));
    there.fn[HISN_SYM_KEY_WEBGL2] = NULL;   // one switch covers both WebGL versions there, but not before
    start(17.0, 2); hisn_web_init(); CHECK(strstr(said(), "features=ok;off=3;"));
    start(16.5, 2); hisn_web_init(); CHECK(strstr(said(), "features=UNAVAILABLE;off=3;"));
    there = newer; there.fn[HISN_SYM_KEY_WEBAUDIO] = NULL;
    start(17.0, 2); hisn_web_init(); CHECK(strstr(said(), "features=UNAVAILABLE;off=3;"));
    there = usual; there.fn[HISN_SYM_UPDATE_SETTINGS] = NULL; there.fn[HISN_SYM_UPDATE_PREFERENCES] = (void *)t_page;
    start(15.3, 2); hisn_web_init(); CHECK(strstr(said(), "features=ok;off=3;extras=9;pdf=none;iokit=none;") && !pdf_off && !sandbox_asked && page() == (gl | audio | extras));
    there.fn[HISN_SYM_UPDATE_PREFERENCES] = NULL;
    start(16.5, 2); hisn_web_init(); CHECK(strstr(said(), "features=UNAVAILABLE;off=0;extras=0;"));

    // whatever does not work is named
    there = usual;
    start(16.5, 4); have_symbols = false; hisn_web_init(); CHECK(strstr(said(), "features=UNAVAILABLE;off=0;extras=0;shared=UNAVAILABLE;"));
    for (int n = 0; n < 5; n++) {   // the hooking library stops working after n functions
        start(16.5, 2); hooks_fail_from = n; hisn_web_init();
        CHECK(!!strstr(said(), n < 2 ? "features=UNAVAILABLE;off=0;extras=0;" : "features=ok;off=3;extras=9;") && !!strstr(said(), ";xslt=UNAVAILABLE;"));
    }
    start(16.5, 1); sandbox_says = 0; hisn_web_init(); CHECK(sandbox_asked == 1 && strstr(said(), ";iokit=UNAVAILABLE;"));
    start(16.5, 1); sandbox_says = -1; hisn_web_init(); CHECK(strstr(said(), ";iokit=UNAVAILABLE;"));
    start(16.5, 1); answers = none; hisn_web_init(); CHECK(strstr(said(), ";pdf=UNAVAILABLE;iokit=UNAVAILABLE;"));
    // Lockdown Mode's rule against web fonts does not reach the page of an SVG picture: on iOS 16 its web processes make no font at all
    there = usual;
    start(16.5, 4); setprogname(LOCKDOWN); hisn_web_init();
    SAME(said(), "jit=off;features=ok;off=5;extras=9;shared=off;fonts=off;pdf=off;iokit=denied;xslt=off;types=1;hooks=7;policy=file");
    SAME(fonts(16.0, 4, LOCKDOWN), "off");
    SAME(fonts(16.5, 4, LOCKDOWN ".Service"), "off");
    SAME(fonts(16.5, 4, PLAIN), "");                  // Safari's excluded sites, and everything below level 4
    SAME(fonts(16.5, 3, LOCKDOWN), "");               // the user's own Lockdown Mode: Hisn claims nothing about it
    SAME(fonts(15.8, 4, LOCKDOWN), "");               // no Lockdown Mode there
    SAME(fonts(17.0, 4, LOCKDOWN), "");               // later versions do not expect this failure: nothing is taken over or claimed
    SAME(fonts(18.0, 4, LOCKDOWN), "");
    SAME(fonts(26.0, 4, LOCKDOWN), "");
    start(16.5, 4); setprogname(LOCKDOWN); answers = none; hisn_web_init(); CHECK(strstr(said(), ";shared=off;fonts=UNAVAILABLE;"));
    start(16.5, 4); setprogname(LOCKDOWN); hooks_fail_from = 0; hisn_web_init(); CHECK(strstr(said(), ";fonts=UNAVAILABLE;"));
    // the longest text fits, with the time at its end
    there = usual; there.fn[HISN_SYM_UPDATE_SETTINGS] = NULL;
    start(16.5, 4); setprogname(LOCKDOWN); answers = none; hooks_fail_from = 0; hisn_web_init(); CHECK(strstr((const char *)hisn_web_state, ";fonts=UNAVAILABLE;") && strstr((const char *)hisn_web_state, ";policy=file;us=") && strlen((const char *)hisn_web_state) + 20 < sizeof hisn_web_state);
    return finish("web process");
}
