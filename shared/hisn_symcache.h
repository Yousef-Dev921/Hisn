// Private WebKit functions are found by NAME once, by root (hisnctl apply), and stored as image-relative
// offsets together with the shared cache UUID. WebContent then needs no slow symbol search (it cost ~107 ms
// per process on an iPhone 14) and never uses an offset that belongs to another iOS build.
#pragma once
#include <stdbool.h>
#include <stdint.h>

#define HISN_WEBKIT_PATH "/System/Library/Frameworks/WebKit.framework/WebKit"
#define HISN_WEBCORE_PATH "/System/Library/PrivateFrameworks/WebCore.framework/WebCore"

typedef enum {
    HISN_SYM_UPDATE_SETTINGS = 0, HISN_SYM_UPDATE_GLOBALS, HISN_SYM_UPDATE_PREFERENCES, HISN_SYM_SET_BOOL,
    HISN_SYM_KEY_WEBGL, HISN_SYM_KEY_WEBGL2, HISN_SYM_KEY_WEBAUDIO, HISN_SYM_KEY_WEBRTC, HISN_SYM_KEY_MATHML, HISN_SYM_KEY_SHARED_WORKER,
    HISN_SYM_KEY_WEBGPU,
    HISN_SYM_KEY_EXTRA_FIRST, HISN_SYM_KEY_EXTRA_LAST = HISN_SYM_KEY_EXTRA_FIRST + 8,
    // for the repairs of web pages in fixes/; from HISN_SYM_WEBCORE_FIRST on in WebCore
    HISN_SYM_SET_COLOR,
    HISN_SYM_WEBCORE_FIRST, HISN_SYM_COMMIT_STYLES = HISN_SYM_WEBCORE_FIRST, HISN_SYM_GET_EFFECT, HISN_SYM_TO_ANIMATION, HISN_SYM_SET_TARGET,
    HISN_SYM_SAME_DOCUMENT,
    HISN_SYM_COUNT
} hisn_sym;

typedef struct { void *fn[HISN_SYM_COUNT]; } hisn_symbols;   // raw (unsigned) addresses, NULL if missing

const char *hisn_sym_name(hisn_sym s);
bool hisn_dsc_uuid(char out[37]);
// First line of the file: iOS build and a checksum of the names, so a Hisn that looks for others searches again.
bool hisn_symcache_header(char out[64]);
// Loads HISN_SYMS_PATH; false when missing, not root-owned, damaged, or made for a different shared cache.
bool hisn_symcache_load(hisn_symbols *out);
// The same for a text in memory, which it changes. `webkit` and `webcore` are where the two libraries begin.
bool hisn_symcache_parse(char *text, unsigned long n, const char *head, const void *webkit, const void *webcore, hisn_symbols *out);
// The last line is a checksum of everything before it: add it, or check it.
bool hisn_symcache_seal(char *buf, unsigned long cap);
bool hisn_symcache_whole(const char *text, unsigned long n);
// Builds the file text using a symbol finder (used by hisnctl). Returns the number of symbols found.
int hisn_symcache_render(char *buf, unsigned long cap, void *(*find)(const char *image, const char *name));
