#include "hisn_symcache.h"
#include "hisn_policy.h"
#include <fcntl.h>
#include <mach-o/dyld.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>
#include <uuid/uuid.h>
#if __has_feature(ptrauth_calls)
#include <ptrauth.h>
#endif

extern bool _dyld_get_shared_cache_uuid(uuid_t uuid);

static const char *const kNames[HISN_SYM_COUNT] = {
    "__ZN6WebKit7WebPage23updateSettingsGeneratedERKNS_19WebPreferencesStoreERN7WebCore8SettingsE",
    "__ZN6WebKit7WebPage26updatePreferencesGeneratedERKNS_19WebPreferencesStoreE",
    "__ZN6WebKit7WebPage17updatePreferencesERKNS_19WebPreferencesStoreE",
    "__ZN6WebKit19WebPreferencesStore18setBoolValueForKeyERKN3WTF6StringEb",
    "__ZN6WebKit17WebPreferencesKey15webGLEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey16webGL2EnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey18webAudioEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey24peerConnectionEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey16mathMLEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey22sharedWorkerEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey16webGPUEnabledKeyEv",   // this name from 17.0 on
    // extras; an iOS version without one of them does not have the feature or calls it differently
    "__ZN6WebKit17WebPreferencesKey27hyperlinkAuditingEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey27speechRecognitionEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey26broadcastChannelEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey25dataListElementEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey25directoryUploadEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey25offscreenCanvasEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey34offscreenCanvasInWorkersEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey23systemPreviewEnabledKeyEv",
    "__ZN6WebKit17WebPreferencesKey32webRTCEncodedTransformEnabledKeyEv",
    "__ZN6WebKit28RemoteGraphicsContextGLProxy26setDrawingBufferColorSpaceERKN7WebCore21DestinationColorSpaceE",
    "__ZN7WebCoreL44jsWebAnimationPrototypeFunction_commitStylesEPN3JSC14JSGlobalObjectEPNS0_9CallFrameE",
    "__ZN7WebCoreL21jsWebAnimation_effectEPN3JSC14JSGlobalObjectExNS0_12PropertyNameE",
    "__ZN7WebCore14JSWebAnimation9toWrappedERN3JSC2VMENS1_7JSValueE",
    "__ZN7WebCoreL26setJSKeyframeEffect_targetEPN3JSC14JSGlobalObjectExxNS0_12PropertyNameE",
    "__ZN7WebCore11FrameLoader18loadInSameDocumentERKN3WTF3URLEPNS_21SerializedScriptValueEb",   // this form only up to iOS 15.3
    "__ZN7WebCore19isFontBinaryAllowedEPKvmNS_34DownloadableBinaryFontAllowedTypesE",   // iOS 16.4 on
};

const char *hisn_sym_name(hisn_sym s) { return s < HISN_SYM_COUNT ? kNames[s] : NULL; }

static bool hisn_dsc_uuid(char out[37]) {
    uuid_t u;
    if (!_dyld_get_shared_cache_uuid(u)) return false;
    uuid_unparse_upper(u, out);
    return true;
}

static uint32_t sum(uint32_t h, const char *s, size_t n) {   // FNV-1a
    while (n--) h = (h ^ (unsigned char)*s++) * 16777619u;
    return h;
}

bool hisn_symcache_header(char out[64]) {
    char uuid[37];
    if (!hisn_dsc_uuid(uuid)) return false;
    uint32_t names = 2166136261u;
    for (int i = 0; i < HISN_SYM_COUNT; i++) names = sum(names, kNames[i], strlen(kNames[i]) + 1);
    snprintf(out, 64, "dsc=%s n=%08x", uuid, names);
    return true;
}

enum { SEAL = 13 };   // "sum=01234567\n"
bool hisn_symcache_seal(char *buf, unsigned long cap) {
    size_t n = strnlen(buf, cap);
    return n + SEAL < cap && snprintf(buf + n, cap - n, "sum=%08x\n", sum(2166136261u, buf, n)) == SEAL;
}

bool hisn_symcache_whole(const char *text, unsigned long n) {
    char want[SEAL + 1];
    if (n <= SEAL) return false;
    snprintf(want, sizeof want, "sum=%08x\n", sum(2166136261u, text, n - SEAL));
    return memcmp(text + n - SEAL, want, SEAL) == 0;
}

static const char *image_of(int sym) { return sym >= HISN_SYM_WEBCORE_FIRST ? HISN_WEBCORE_PATH : HISN_WEBKIT_PATH; }
static const struct mach_header *header_of(const char *image) {
    for (uint32_t i = _dyld_image_count(); i-- > 0;) {
        const char *n = _dyld_get_image_name(i);
        if (!n) continue;
        size_t l = strlen(n), w = strlen(image);
        if (l >= w && strcmp(n + l - w, image) == 0) return _dyld_get_image_header(i);   // also under /System/Cryptexes/OS
    }
    return NULL;
}

bool hisn_symcache_parse(char *text, unsigned long n, const char *head, const void *webkit, const void *webcore, hisn_symbols *out) {
    memset(out, 0, sizeof *out);
    if (!hisn_symcache_whole(text, n)) return false;
    char *save = NULL, *line = strtok_r(text, "\n", &save);
    if (!line || strcmp(line, head)) return false;
    while ((line = strtok_r(NULL, "\n", &save))) {
        char *end = NULL;
        unsigned long long off = strtoull(line, &end, 16);
        if (!off || off & 3 || off > 0x10000000ULL || !end || *end != ' ') continue;
        for (int i = 0; i < HISN_SYM_COUNT; i++)
            if (!strcmp(end + 1, kNames[i])) out->fn[i] = (char *)(uintptr_t)(i >= HISN_SYM_WEBCORE_FIRST ? webcore : webkit) + off;
    }
    return true;
}

bool hisn_symcache_load(hisn_symbols *out) {
    memset(out, 0, sizeof *out);
    char head[64], buf[HISN_SYMS_MAX];
    const struct mach_header *webkit = header_of(HISN_WEBKIT_PATH), *webcore = header_of(HISN_WEBCORE_PATH);
    if (!webkit || !webcore || !hisn_symcache_header(head)) return false;
    int fd = open(HISN_SYMS_PATH, O_RDONLY | O_CLOEXEC | O_NOFOLLOW);
    if (fd < 0) return false;
    struct stat st;
    ssize_t n = -1;
    if (fstat(fd, &st) == 0 && st.st_uid == 0 && !(st.st_mode & (S_IWGRP | S_IWOTH))) n = read(fd, buf, sizeof buf - 1);
    close(fd);
    if (n <= 0) return false;
    buf[n] = 0;
    return hisn_symcache_parse(buf, (unsigned long)n, head, webkit, webcore, out);
}

int hisn_symcache_render(char *buf, unsigned long cap, void *(*find)(const char *, const char *)) {
    char head[64];
    const struct mach_header *webkit = header_of(HISN_WEBKIT_PATH), *webcore = header_of(HISN_WEBCORE_PATH);
    if (!webkit || !webcore || !hisn_symcache_header(head)) return -1;
    unsigned long used = (unsigned long)snprintf(buf, cap, "%s\n", head);
    int found = 0;
    for (int i = 0; i < HISN_SYM_COUNT; i++) {
        const struct mach_header *base = i >= HISN_SYM_WEBCORE_FIRST ? webcore : webkit;
        void *p = find(image_of(i), kNames[i]);
#if __has_feature(ptrauth_calls)
        p = ptrauth_strip(p, ptrauth_key_function_pointer);
#endif
        p = (void *)((uintptr_t)p & 0x0000007FFFFFFFFFULL);
        if (!p || (uintptr_t)p <= (uintptr_t)base || used >= cap) continue;
        used += (unsigned long)snprintf(buf + used, cap - used, "%llx %s\n", (unsigned long long)((uintptr_t)p - (uintptr_t)base), kNames[i]);
        found++;
    }
    return found;
}
