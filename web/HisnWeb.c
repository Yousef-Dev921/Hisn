// HisnWeb: runs only inside the processes that show web pages (com.apple.WebKit.WebContent and its later names).
//  1. JavaScriptCore compilers are limited through JSC's own option variables. No function is patched.
//  2. WebGL / Web Audio / WebRTC / MathML and a few rarely used features are switched off with WebKit's own preference
//     store, the same switches Apple's Lockdown Mode uses, where WebKit copies the store into a page or worker. This is
//     skipped when nothing is disabled or when the symbol file does not match this iOS build.
//  3. XSLT is blocked at the public libxslt functions that compile a stylesheet, so libxslt bugs are out of
//     reach of web pages. Pages see an ordinary "stylesheet could not be compiled" failure.
//  4. iOS 16 has a sandbox switch that denies IOKit to WebContent but leaves it off. It is turned on here. The kernel
//     enforces it, so code running in WebContent cannot turn it off again. From iOS 17 on, IOKit is always denied.
//  5. Images on web pages go through the same allow-list and validators as in HisnMedia, and from iOS 16 on PDF files
//     used as images are not decoded.
//  6. On iOS 16 the web processes of Lockdown Mode make a web font only from a file on Apple's Lockdown Mode list (none
//     before 16.4), also inside SVG pictures, which Lockdown Mode itself misses.
#include "../shared/hisn_policy.h"
#include "../shared/hisn_symcache.h"
#include "../shared/hisn_imageio.h"
#include <stdio.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <pthread.h>
#include <stdlib.h>
#include <string.h>
#include <substrate.h>
#include <time.h>
#if __has_feature(ptrauth_calls)
#include <ptrauth.h>
#define SIGN(p) ptrauth_sign_unauthenticated((p), ptrauth_key_function_pointer, 0)
#else
#define SIGN(p) (p)
#endif

// Read from outside the process by `hisnctl verify` (WebContent's sandbox allows neither logs nor files).
__attribute__((used, visibility("default"))) volatile char hisn_web_state[224] = "HISNWEB1:";

typedef const void *(*key_fn)(void);
typedef bool (*set_bool_fn)(void *store, const void *key, bool value);
static set_bool_fn set_bool;
static key_fn off_keys[20];
static int off_count;
static bool hooked;

static void switch_off(void *store) { for (int i = 0; i < off_count; i++) set_bool(store, off_keys[i](), false); }

// Pages, service workers and shared workers all copy the store into their settings with these two functions.
static void (*orig_settings)(void *store, void *settings), (*orig_globals)(void *store);
static void hisn_settings(void *store, void *settings) { switch_off(store); orig_settings(store, settings); }
static void hisn_globals(void *store) { switch_off(store); orig_globals(store); }
// Up to iOS 15.3 the first one does not exist: this one covers pages, and the second one what service workers copy.
static void (*orig_page)(void *page, void *store);
static void hisn_page(void *page, void *store) { switch_off(store); orig_page(page, store); }

// Every way to compile a stylesheet: script and external files use the first, a stylesheet inside the page itself uses
// the second, and both can continue in the third. Without a compiled stylesheet no transformation can start.
// Returning NULL is libxslt's documented failure result; the caller keeps ownership of the document.
static void *(*orig_xslt[3])(void *, void *);
static void *hisn_xslt(void *doc, void *parent) { (void)doc; (void)parent; return NULL; }
static bool disable_xslt(void) {
    static const char *const names[3] = { "xsltParseStylesheetDoc", "xsltLoadStylesheetPI", "xsltParseStylesheetImportedDoc" };
    void *h = dlopen("/usr/lib/libxslt.1.dylib", RTLD_LAZY | RTLD_LOCAL);
    bool all = h != NULL;
    for (int i = 0; i < 3 && h; i++) {
        void *f = dlsym(h, names[i]);
        if (f) MSHookFunction(f, (void *)hisn_xslt, (void **)&orig_xslt[i]);
        all &= orig_xslt[i] != NULL;
    }
    return all;
}

static const char *deny_iokit(void) {
    if (__builtin_available(iOS 17.0, *)) return "system";
    if (__builtin_available(iOS 16.0, *)) {} else return "none";   // the switch does not exist yet
    int (*enable)(const char *, audit_token_t) = (int (*)(const char *, audit_token_t))dlsym(RTLD_DEFAULT, "sandbox_enable_state_flag");
    audit_token_t t;
    mach_msg_type_number_t n = TASK_AUDIT_TOKEN_COUNT;
    if (!enable || task_info(mach_task_self(), TASK_AUDIT_TOKEN, (task_info_t)&t, &n) != KERN_SUCCESS) return "UNAVAILABLE";
    return enable("BlockIOKitInWebContentSandbox", t) == 1 ? "denied" : "UNAVAILABLE";
}

// ImageIO accepts one allow-list per process. No WebKit version up to 16.5 sets one in WebContent, but if another build
// does, its call would now fail, and WebKit treats failures of this kind as fatal. Ours is as strict, so report success.
static int (*orig_types)(CFArrayRef);
static int types_already_set(CFArrayRef a) { (void)a; return 0; }

static void note(const char *s) { strlcat((char *)hisn_web_state, s, sizeof hisn_web_state); }

// PDF is only ever decoded in this process for <img src="file.pdf">, which no other browser supports. The switch is the
// one WebKit uses in Lockdown Mode. It stays on until the process ends and does not concern Safari's PDF viewer.
static const char *deny_pdf(void) {
    if (__builtin_available(iOS 16.0, *)) {} else return "none";   // came with Lockdown Mode
    void (*enter)(void) = (void (*)(void))dlsym(RTLD_DEFAULT, "CGEnterLockdownModeForPDF");
    if (enter) enter();
    return enter ? "off" : "UNAVAILABLE";
}

// Lockdown Mode's rule against downloaded fonts is a setting of the page. An SVG picture is laid out on a page of its own,
// which WebKit makes with default settings and hands the rule on to only from version 624. So on iOS 16, in the web
// processes of Lockdown Mode, every font made from bytes is checked where CoreText gets it. Refusing is returning NULL:
// WebKit takes that like a font that cannot be read.
// Not from iOS 17 on: WebKit reads the font there before it asks CoreText and does not expect this answer.
//
// From 16.4 on Lockdown Mode loads the fonts on a list in WebKit, and so does this: Apple's own function is asked, which
// compares the SHA-256 of the whole file. Its last argument is WebKit's enum DownloadableBinaryFontAllowedTypes (0 any,
// 1 only the listed ones, 2 none). Before 16.4, or without the function, no web font is made at all.
typedef bool (*font_check_fn)(const void *data, size_t size, uint8_t allowed);
static font_check_fn font_check;
static int font_check_answer;   // 0 not asked yet, 1 it answers as expected, -1 it does not
static CFArrayRef (*orig_fonts)(CFDataRef);
static CFArrayRef no_fonts(CFDataRef data) { (void)data; return NULL; }

// Asked once about something that is not a font. Other answers mean that the function on this build is not the one that
// it is taken for: then every font is refused, and the state text says so.
static bool font_check_trusted(void) {
    if (!font_check_answer) {
        font_check_answer = font_check("Hisn", 4, 0) && !font_check("Hisn", 4, 1) && !font_check("Hisn", 4, 2) ? 1 : -1;
        char *s = font_check_answer < 0 ? strstr((char *)hisn_web_state, "=listed;") : NULL;
        if (s) { memcpy(s, "=off", 4); memmove(s + 4, s + 7, strlen(s + 7) + 1); }
    }
    return font_check_answer > 0;
}

// Apple's function keeps its list without locks and in texts that belong to one thread, so only the main thread asks it.
// A font that a worker loads is refused.
static CFArrayRef listed_fonts(CFDataRef data) {
    if (!data || !orig_fonts || !pthread_main_np() || !font_check_trusted() || !font_check(CFDataGetBytePtr(data), (size_t)CFDataGetLength(data), 1)) return NULL;
    return orig_fonts(data);
}

static void deny_fonts(void) {
    if (__builtin_available(iOS 17.0, *)) return;
    if (__builtin_available(iOS 16.0, *)) {} else return;   // no Lockdown Mode before
    if (!strstr(getprogname(), ".CaptivePortal")) return;   // the name WebKit gives the processes of Lockdown Mode
    if (__builtin_available(iOS 16.4, *)) {
        hisn_symbols s;
        if (hisn_symcache_load(&s) && s.fn[HISN_SYM_FONT_CHECK]) font_check = (font_check_fn)SIGN(s.fn[HISN_SYM_FONT_CHECK]);
    }
    void *f = dlsym(RTLD_DEFAULT, "CTFontManagerCreateFontDescriptorsFromData");
    if (f) MSHookFunction(f, font_check ? (void *)listed_fonts : (void *)no_fonts, (void **)&orig_fonts);
    note(!orig_fonts ? ";fonts=UNAVAILABLE" : font_check ? ";fonts=listed" : ";fonts=off");
}

// Returns whether everything in the policy could be applied; `extras` tells how many of the small features were found
// and `shared` whether shared workers were (only looked for with Lockdown Mode).
static bool disable_features(const hisn_policy *p, int *extras, bool *shared) {
    // Not every version has all of them: from 17.0 one switch covers both WebGL versions, and MathML has none before 15.4.
    // WebGPU follows WebGL. Its switch has this name from 17.0 on, and pages can use it from 26.0 on.
    bool webgl2 = true, webgpu = false, mathml = false;
    if (__builtin_available(iOS 17.0, *)) { webgl2 = false; webgpu = true; }
    if (__builtin_available(iOS 15.4, *)) mathml = true;
    const struct { bool on, always; hisn_sym sym; } want[] = {
        { p->web_webgl, true, HISN_SYM_KEY_WEBGL }, { p->web_webgl, webgl2, HISN_SYM_KEY_WEBGL2 }, { p->web_webgl, webgpu, HISN_SYM_KEY_WEBGPU },
        { p->web_webaudio, true, HISN_SYM_KEY_WEBAUDIO }, { p->web_webrtc, true, HISN_SYM_KEY_WEBRTC },
        { p->web_mathml, mathml, HISN_SYM_KEY_MATHML },
    };
    hisn_symbols s;
    bool need = !p->web_extras || p->web_native_lockdown;
    for (size_t i = 0; i < sizeof want / sizeof *want; i++) need |= !want[i].on;
    if (!need) return true;
    if (!hisn_symcache_load(&s) || !s.fn[HISN_SYM_SET_BOOL]) return false;
    bool all = true;
    for (size_t i = 0; i < sizeof want / sizeof *want; i++) {
        if (want[i].on) continue;
        if (s.fn[want[i].sym]) off_keys[off_count++] = (key_fn)SIGN(s.fn[want[i].sym]);
        else if (want[i].always) all = false;
    }
    // Seen on 16.5: with Lockdown Mode, shared workers still run in an ordinary process without it (they kept IndexedDB).
    *shared = p->web_native_lockdown && s.fn[HISN_SYM_KEY_SHARED_WORKER];
    if (*shared) off_keys[off_count++] = (key_fn)SIGN(s.fn[HISN_SYM_KEY_SHARED_WORKER]);
    for (int i = HISN_SYM_KEY_EXTRA_FIRST; !p->web_extras && i <= HISN_SYM_KEY_EXTRA_LAST; i++)
        if (s.fn[i]) { off_keys[off_count++] = (key_fn)SIGN(s.fn[i]); ++*extras; }
    if (!off_count) return all;   // only MathML is off, and this version has no switch for it
    set_bool = (set_bool_fn)SIGN(s.fn[HISN_SYM_SET_BOOL]);
    if (s.fn[HISN_SYM_UPDATE_SETTINGS] && s.fn[HISN_SYM_UPDATE_GLOBALS]) {
        MSHookFunction(SIGN(s.fn[HISN_SYM_UPDATE_SETTINGS]), (void *)hisn_settings, (void **)&orig_settings);
        MSHookFunction(SIGN(s.fn[HISN_SYM_UPDATE_GLOBALS]), (void *)hisn_globals, (void **)&orig_globals);
        hooked = orig_settings && orig_globals;
    } else if (s.fn[HISN_SYM_UPDATE_PREFERENCES]) {
        MSHookFunction(SIGN(s.fn[HISN_SYM_UPDATE_PREFERENCES]), (void *)hisn_page, (void **)&orig_page);
        if (s.fn[HISN_SYM_UPDATE_GLOBALS]) MSHookFunction(SIGN(s.fn[HISN_SYM_UPDATE_GLOBALS]), (void *)hisn_globals, (void **)&orig_globals);
        hooked = orig_page && (!s.fn[HISN_SYM_UPDATE_GLOBALS] || orig_globals);
    }
    return all && hooked;
}

__attribute__((constructor)) static void hisn_web_init(void) {
    uint64_t t0 = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    hisn_policy p;
    if (!hisn_policy_load(&p)) { note("off"); return; }
    if (p.web_jit == HISN_JIT_OFF) {
        setenv("JSC_useJIT", "false", 1);
        setenv("JSC_useWasm", "false", 1);   // follows from useJIT up to iOS 18.3; later versions would interpret WebAssembly
        // Apple does this in Lockdown Mode too: no arrays that hold raw numbers, which memory corruption exploits often use. Needs a
        // disabled JIT. Versions before 16.4 do not know it and ignore it.
        setenv("JSC_allowDoubleShape", "false", 1);
        note("jit=off;");
    }
    else if (p.web_jit == HISN_JIT_BASELINE) {
        setenv("JSC_useDFGJIT", "false", 1);
        setenv("JSC_useFTLJIT", "false", 1);
        // The optimizing compiler of WebAssembly. Large modules would still use its code generator (B3) without the threshold.
        setenv("JSC_useOMGJIT", "false", 1);
        setenv("JSC_webAssemblyBBQAirModeThreshold", "0", 1);
        note("jit=baseline;");
    } else note("jit=full;");
    char b[96];
    int extras = 0;
    bool shared = false, ok = disable_features(&p, &extras, &shared);
    snprintf(b, sizeof b, "features=%s;off=%d;extras=%d", ok ? "ok" : "UNAVAILABLE", hooked ? off_count - extras - shared : 0, hooked ? extras : 0);
    note(b);
    if (p.web_native_lockdown) note(shared && hooked ? ";shared=off" : ";shared=UNAVAILABLE");
    if (p.web_native_lockdown) deny_fonts();
    if (p.media_types) { note(";pdf="); note(deny_pdf()); }
    if (p.web_sandbox) { note(";iokit="); note(deny_iokit()); }
    if (!p.web_xslt) note(disable_xslt() ? ";xslt=off" : ";xslt=UNAVAILABLE");
    hisn_imageio_protect(&p, p.level < 3);
    void *set = hisn_imageio.types == 1 ? dlsym(RTLD_DEFAULT, "CGImageSourceSetAllowableTypes") : NULL;
    if (set) MSHookFunction(set, (void *)types_already_set, (void **)&orig_types);
    snprintf(b, sizeof b, ";types=%d;hooks=%d;policy=%s;us=%llu", hisn_imageio.types, hisn_imageio.hooks, p.from_file ? "file" : "default",
             (clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - t0) / 1000);
    note(b);
}
