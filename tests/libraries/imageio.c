// shared/hisn_imageio.c with the Mac's ImageIO behind it: a malformed file never gets there, a good one always does.
#include "phone.h"
#include <CoreGraphics/CoreGraphics.h>
static int reads;   // how often the bytes behind an address were asked for
static int no_body;   // the address answers without a byte, like an error page without a body: iOS then makes no provider
static CGDataProviderRef t_read(CFURLRef u) { reads++; return no_body ? NULL : CGDataProviderCreateWithURL(u); }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static Boolean t_resource(CFAllocatorRef a, CFURLRef u, CFDataRef *d, CFDictionaryRef *p, CFArrayRef w, SInt32 *e) {   // and CoreFoundation gives no bytes
    if (!no_body) return CFURLCreateDataAndPropertiesFromResource(a, u, d, p, w, e);
    *d = CFDataCreate(NULL, NULL, 0);
    return true;
}
#pragma clang diagnostic pop
#define CGDataProviderCreateWithURL t_read   // every read of an address starts with it
#define CFURLCreateDataAndPropertiesFromResource t_resource
#include "../../shared/hisn_imageio.c"

static int reached;   // how often data came through
static CGDataProviderRef good;   // so that the Mac's ImageIO never has to open the malformed file
static CGImageSourceRef t_data(CFDataRef d, CFDictionaryRef o) { reached += CFDataGetLength(d) > 0; return CGImageSourceCreateWithData(d, o); }
static int by_url;   // how often an address itself was handed on
static CGImageSourceRef t_url(CFURLRef u, CFDictionaryRef o) { reached++; by_url++; return CGImageSourceCreateWithURL(u, o); }
static CGImageSourceRef t_prov(CGDataProviderRef p, CFDictionaryRef o) { (void)p; return CGImageSourceCreateWithDataProvider(good, o); }
static void t_upd(CGImageSourceRef s, CFDataRef d, bool f) { (void)s; (void)d; (void)f; reached++; }
static void t_updp(CGImageSourceRef s, CGDataProviderRef p, bool f) { (void)s; (void)p; (void)f; reached++; }
static OSStatus t_anim_url(CFURLRef u, CFDictionaryRef o, CGImageSourceAnimationBlock b) { (void)u; (void)o; (void)b; reached++; by_url++; return 0; }
static OSStatus t_anim_data(CFDataRef d, CFDictionaryRef o, CGImageSourceAnimationBlock b) { (void)d; (void)o; (void)b; reached++; return 0; }

static CFDataRef load(const char *path) {
    static UInt8 b[1 << 20];
    FILE *f = fopen(path, "rb");
    size_t n = f ? fread(b, 1, sizeof b, f) : 0;
    if (f) fclose(f);
    CHECK(n > 16 && n < sizeof b);
    return CFDataCreate(NULL, b, (CFIndex)n);
}
static bool empty(CGImageSourceRef s) { bool e = s && !CGImageSourceGetType(s); if (s) CFRelease(s); return e; }   // what apps get instead of a refused image

static CFArrayRef list;   // the types that ImageIO was asked to accept
static OSStatus list_answer;
static OSStatus t_allow(CFArrayRef a) { if (list) CFRelease(list); list = CFRetain(a); return list_answer; }
static bool allowed(const char *t) { CFStringRef s = CFStringCreateWithCString(NULL, t, kCFStringEncodingASCII); bool r = list && CFArrayContainsValue(list, CFRangeMake(0, CFArrayGetCount(list)), s); CFRelease(s); return r; }
static const answer known[] = {{"CGImageSourceSetAllowableTypes", (void *)t_allow}, {0}}, unknown[] = {{"CGImageSourceSetAllowableTypes", NULL}, {0}};
static void protect(int level, bool jp2, int working) {
    hisn_policy p;
    hisn_policy_defaults(&p, level);
    memset(&hisn_imageio, 0, sizeof hisn_imageio); hook_count = 0; hooks_fail_from = working;
    o_data = NULL; o_url = NULL; o_prov = NULL; o_upd = NULL; o_updp = NULL; o_anim_url = NULL; o_anim_data = NULL;
    if (!working) p.media_verify = false;
    hisn_imageio_protect(&p, jp2);
}

static void try(const char *path, const char *good_path, bool bad) {
    CFDataRef d = load(path), g = load(good_path);
    CFIndex n = CFDataGetLength(d);
    CFURLRef u = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8 *)path, (CFIndex)strlen(path), false);
    CGDataProviderRef p = CGDataProviderCreateWithCFData(d);
    CGImageSourceRef s = CGImageSourceCreateIncremental(NULL);
    CGImageSourceAnimationBlock b = ^(size_t i, CGImageRef image, bool *stop) { (void)i; (void)image; (void)stop; };
    good = CGDataProviderCreateWithCFData(g);
    uint32_t before = hisn_imageio.rejected;
#define EACH(call, want) do { reached = 0; call; CHECK(reached == (want)); } while (0)
    EACH(CHECK(empty(h_data(d, NULL)) == bad), !bad);
    EACH(CHECK(empty(h_url(u, NULL)) == bad), !bad);
    CHECK(empty(h_prov(p, NULL)) == bad);
    EACH(CHECK(h_anim_data(d, NULL, b) == (bad ? kCGImageAnimationStatus_CorruptInputImage : 0)), !bad);
    EACH(CHECK(h_anim_url(u, NULL, b) == (bad ? kCGImageAnimationStatus_CorruptInputImage : 0)), !bad);
    EACH(h_updp(s, p, true), !bad);
    EACH(h_upd(s, d, true), !bad);
    CHECK(hisn_imageio.rejected - before == (bad ? 7u : 0u));
    char text[24]; snprintf(text, sizeof text, "HISNIMG1:%u", hisn_imageio.rejected);
    if (bad) SAME((const char *)hisn_image_state, text);
    // a download piece by piece: what was not checked never goes on, and a cut-off piece is not counted as malformed
    CGImageSourceRef t = CGImageSourceCreateIncremental(NULL);
    before = hisn_imageio.rejected; reached = 0;
    for (int i = 1; i < 40; i++) {
        CFDataRef part = CFDataCreate(NULL, CFDataGetBytePtr(d), n * i / 40);
        int was = reached; h_upd(t, part, false);
        CHECK(reached == was || !needs_check(part) || !bad_bytes(CFDataGetBytePtr(part), (size_t)CFDataGetLength(part), false));
        CFRelease(part);
    }
    CHECK(hisn_imageio.rejected == before);
    EACH(h_upd(t, d, false); h_upd(t, d, true), bad ? 0 : reached); CHECK(bad || reached);
    CFRelease(s); CFRelease(t); CFRelease(u); CFRelease(d); CFRelease(g); CGDataProviderRelease(p); CGDataProviderRelease(good);
}

// Addresses that are not files: the bytes are read once, checked, and those bytes are what ImageIO gets; never the address.
// Animation takes files only: an address is neither read nor handed on.
static CFURLRef address(const char *head, CFDataRef d) {   // head, then d in base64
    static const char a[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    static char t[3 << 20];
    size_t n = d ? (size_t)CFDataGetLength(d) : 0, at = strlcpy(t, head, sizeof t);
    const UInt8 *x = d ? CFDataGetBytePtr(d) : NULL;
    for (size_t i = 0; i < n; i += 3) {
        uint32_t v = (uint32_t)x[i] << 16 | (i + 1 < n ? (uint32_t)x[i + 1] << 8 : 0) | (i + 2 < n ? x[i + 2] : 0);
        t[at++] = a[v >> 18]; t[at++] = a[v >> 12 & 63];
        t[at++] = i + 1 < n ? a[v >> 6 & 63] : '='; t[at++] = i + 2 < n ? a[v & 63] : '=';
    }
    return CFURLCreateWithBytes(NULL, (const UInt8 *)t, (CFIndex)at, kCFStringEncodingUTF8, NULL);
}
static void addresses(const char *path, bool bad) {
    CFDataRef d = load(path);
    CFURLRef u = address("data:application/octet-stream;base64,", d);
    CGImageSourceAnimationBlock b = ^(size_t i, CGImageRef image, bool *stop) { (void)i; (void)image; (void)stop; };
    good = CGDataProviderCreateWithCFData(d);
    uint32_t before = hisn_imageio.rejected;
    int u0 = by_url;
    reached = 0; reads = 0; CHECK(empty(h_url(u, NULL)) == bad); CHECK(reached == !bad && reads == 1);
    reached = 0; reads = 0; CHECK(h_anim_url(u, NULL, b) == -50); CHECK(!reached && !reads);
    CHECK(by_url == u0);
    CHECK(hisn_imageio.rejected - before == (bad ? 1u : 0u));
    CFRelease(u); CFRelease(d); CGDataProviderRelease(good);
}
static void unreadable(const char *good_path) {
    CGImageSourceAnimationBlock b = ^(size_t i, CGImageRef image, bool *stop) { (void)i; (void)image; (void)stop; };
    char text[2048];
    // nothing can be read behind these, so the answer is NULL, as ImageIO's own, and nothing is handed to it; the last one
    // names a local file in its path
    snprintf(text, sizeof text, "http://127.0.0.1:9%s", realpath(good_path, (char[1024]){0}));
    const char *list[] = {"data:image/webp;base64,UklGR!!!", "data:image/webp;base64", text};
    for (int i = 0; i < 3; i++) {
        CFURLRef u = address(list[i], NULL);
        CHECK(u);
        int u0 = by_url;
        reached = 0; CHECK(!h_url(u, NULL));
        reads = 0; CHECK(h_anim_url(u, NULL, b) == -50);
        CHECK(!reached && !reads && by_url == u0);
        CFRelease(u);
    }
    CFURLRef u = address(text, NULL);
    no_body = 1;
    CHECK(!h_url(u, NULL));
    no_body = 0;
    CFRelease(u);
    // a data: address that was read but holds no picture: still an empty source, not NULL
    u = address("data:,", NULL);
    CHECK(empty(h_url(u, NULL)));
    CFRelease(u);
}

int main(int c, char **v) {   // GOOD MALFORMED, any number of pairs
    if (c < 3 || c % 2 == 0) return 2;
    o_data = t_data; o_url = t_url; o_prov = t_prov; o_upd = t_upd; o_updp = t_updp; o_anim_url = t_anim_url; o_anim_data = t_anim_data;
    for (int i = 1; i < c; i += 2) { try(v[i], v[i], false); try(v[i + 1], v[i], true); addresses(v[i], false); addresses(v[i + 1], true); unreadable(v[i]); }

    ios = 16.5; answers = known; list_answer = 0;
    protect(1, true, 7); CHECK(hisn_imageio.types == 1 && hisn_imageio.hooks == 7 && hook_count == 7);
    CHECK(allowed("public.jpeg") && allowed("public.heic") && allowed("com.compuserve.gif") && allowed("public.jpeg-2000") && !allowed("com.adobe.raw-image") && !allowed("com.adobe.photoshop-image") && !allowed("com.adobe.pdf") && !allowed("org.khronos.ktx"));
    void *const entry[] = {(void *)CGImageSourceCreateWithData, (void *)CGImageSourceCreateWithURL, (void *)CGImageSourceCreateWithDataProvider, (void *)CGImageSourceUpdateData,
                           (void *)CGImageSourceUpdateDataProvider, (void *)CGAnimateImageAtURLWithBlock, (void *)CGAnimateImageDataWithBlock};
    for (int i = 0; i < 7; i++) CHECK(replaced(entry[i]));
    protect(3, false, 7); CHECK(!allowed("public.jpeg-2000") && allowed("public.jpeg"));
    protect(1, true, 5); CHECK(hisn_imageio.hooks == 5);   // counted only when it works
    protect(1, true, 0); CHECK(hisn_imageio.hooks == 0 && !hook_count && hisn_imageio.types == 1);
    list_answer = -1; protect(1, true, 7); CHECK(hisn_imageio.types == -2);   // refused, and the Mac still knows more types than the list
    answers = unknown; protect(1, true, 7); CHECK(hisn_imageio.types == -1);
    answers = known; ios = 17.2; protect(1, true, 7); CHECK(hisn_imageio.types == 2 && hisn_imageio.hooks == 7);
    return finish("image hooks");
}
