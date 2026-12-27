#include "hisn_imageio.h"
#include "hisn_verify.h"
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <ImageIO/ImageIO.h>
#include <dlfcn.h>
#include <fcntl.h>
#include <os/lock.h>
#include <stdio.h>
#include <string.h>
#include <substrate.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>

hisn_imageio_state hisn_imageio;
// Rejection counter as text, read from outside the process by `hisnctl verify`.
__attribute__((used, visibility("default"))) volatile char hisn_image_state[24] = "HISNIMG1:0";

// 1. Apple's own process-wide allow-list. On an iPhone 14 / 16.5 it cuts the decodable formats from 56 to 13 in
//    0.04 ms. It can be set once per process; from iOS 17.2 WebKit and others set their own, so it is left alone there (types=2 then means "not set by Hisn").
static const char *const kTypes[] = {
    "public.jpeg", "public.png", "com.compuserve.gif", "public.heic", "public.heics", "public.heif", "public.avif",
    "public.avis", "public.webp", "com.google.webp", "org.webmproject.webp", "public.tiff", "public.mpo-image",
    "com.microsoft.bmp", "com.microsoft.ico",
};

static int restrict_types(bool jp2) {
    if (__builtin_available(iOS 17.2, *)) return 2;
    OSStatus (*set)(CFArrayRef) = (OSStatus (*)(CFArrayRef))dlsym(RTLD_DEFAULT, "CGImageSourceSetAllowableTypes");
    if (!set) return -1;
    CFMutableArrayRef a = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
    if (!a) return -2;
    for (size_t i = 0; i < sizeof kTypes / sizeof *kTypes; i++) {
        CFStringRef s = CFStringCreateWithCString(NULL, kTypes[i], kCFStringEncodingASCII);
        if (s) { CFArrayAppendValue(a, s); CFRelease(s); }
    }
    if (jp2 && CFArrayGetCount(a)) CFArrayAppendValue(a, CFSTR("public.jpeg-2000"));
    OSStatus r = CFArrayGetCount(a) ? set(a) : -1;   // an empty list would disable every format
    CFRelease(a);
    if (r == noErr) return 1;
    // Rejected. In WebKit's lockdown process that is because a stricter list is already in force; count to be sure.
    CFArrayRef now = CGImageSourceCopyTypeIdentifiers();
    CFIndex n = now ? CFArrayGetCount(now) : 0;
    if (now) CFRelease(now);
    return n > 0 && n <= (CFIndex)(sizeof kTypes / sizeof *kTypes) ? 2 : -2;
}

// 2. Structural validators in front of the decoder. Only WebP and TIFF/DNG are inspected; everything else costs one
//    look at the first bytes.
static bool counted(bool bad) {
    if (bad) snprintf((char *)hisn_image_state + 9, sizeof hisn_image_state - 9, "%u", __atomic_add_fetch(&hisn_imageio.rejected, 1, __ATOMIC_RELAXED));
    return bad;
}
static bool bad_bytes(const uint8_t *b, size_t n, bool count) {
    if (!b || n < 16) return false;
    hisn_type t = hisn_sniff(b, n);
    if (t != HISN_T_WEBP && t != HISN_T_TIFF_DNG) return false;
    bool bad = hisn_verify_image(b, n) != HISN_OK;
    return count ? counted(bad) : bad;
}
static bool bad_data(CFDataRef d) {
    return d && CFGetTypeID(d) == CFDataGetTypeID() && bad_bytes(CFDataGetBytePtr(d), (size_t)CFDataGetLength(d), true);
}
bool hisn_imageio_bad_url(CFURLRef u) {
    char path[1024];
    if (!u || CFGetTypeID(u) != CFURLGetTypeID() || !CFURLGetFileSystemRepresentation(u, true, (UInt8 *)path, sizeof path)) return false;
    int fd = open(path, O_RDONLY | O_CLOEXEC);
    if (fd < 0) return false;
    bool bad = false, changed = true;
    struct stat st, now;
    uint8_t head[16];
    // An app may rewrite the file at the same time. MAP_RESILIENT_MEDIA returns zeros instead of crashing for a part
    // that was removed, and a file that changed during the check is checked again. A later change is not noticed.
    for (int i = 0; i < 3 && changed; i++) {
        bad = changed = false;
        if (fstat(fd, &st) || !S_ISREG(st.st_mode) || st.st_size < 16 || pread(fd, head, sizeof head, 0) != (ssize_t)sizeof head) break;
        hisn_type t = hisn_sniff(head, sizeof head);
        if (t != HISN_T_WEBP && t != HISN_T_TIFF_DNG) break;
        void *m = mmap(NULL, (size_t)st.st_size, PROT_READ, MAP_PRIVATE | MAP_RESILIENT_MEDIA, fd, 0);
        if (m == MAP_FAILED) { bad = true; break; }   // never let a file through that could not be checked
        bad = bad_bytes(m, (size_t)st.st_size, false);
        munmap(m, (size_t)st.st_size);
        changed = !fstat(fd, &now) && (now.st_size != st.st_size || now.st_mtimespec.tv_sec != st.st_mtimespec.tv_sec || now.st_mtimespec.tv_nsec != st.st_mtimespec.tv_nsec);
    }
    close(fd);
    return counted(bad);
}
static bool risky_type(CFStringRef t) {
    static CFStringRef const part[] = { CFSTR("webp"), CFSTR("tiff"), CFSTR("raw") };
    for (int i = 0; i < 3; i++) if (CFStringFind(t, part[i], 0).length) return true;
    return false;
}
static bool bad_provider(CGImageSourceRef made, CGDataProviderRef p) {
    CFStringRef t = CGImageSourceGetType(made);   // header only, no pixel decoding
    if (!p || !t || !risky_type(t)) return false;
    CFDataRef d = CGDataProviderCopyData(p);
    bool bad = d ? bad_data(d) : counted(true);
    if (d) CFRelease(d);
    return bad;
}

static CGImageSourceRef (*o_data)(CFDataRef, CFDictionaryRef);
static CGImageSourceRef (*o_url)(CFURLRef, CFDictionaryRef);
static CGImageSourceRef (*o_prov)(CGDataProviderRef, CFDictionaryRef);
static void (*o_upd)(CGImageSourceRef, CFDataRef, bool);
static void (*o_updp)(CGImageSourceRef, CGDataProviderRef, bool);

static OSStatus (*o_anim_url)(CFURLRef, CFDictionaryRef, CGImageSourceAnimationBlock);
static OSStatus (*o_anim_data)(CFDataRef, CFDictionaryRef, CGImageSourceAnimationBlock);

// What ImageIO itself returns for data it cannot read: a source without images. Apps may not check for NULL.
static CGImageSourceRef refused(CFDictionaryRef o) {
    CFDataRef none = CFDataCreate(NULL, NULL, 0);
    CGImageSourceRef s = none ? o_data(none, o) : NULL;
    if (none) CFRelease(none);
    return s;
}
static CGImageSourceRef h_data(CFDataRef d, CFDictionaryRef o) { return bad_data(d) ? refused(o) : o_data(d, o); }
static CGImageSourceRef h_prov(CGDataProviderRef p, CFDictionaryRef o) {
    CGImageSourceRef s = o_prov(p, o);
    if (s && bad_provider(s, p)) { CFRelease(s); return refused(o); }
    return s;
}
static bool is_address(CFURLRef u) {   // a URL that is not a file
    CFStringRef scheme = u && CFGetTypeID(u) == CFURLGetTypeID() ? CFURLCopyScheme(u) : NULL;
    bool other = scheme && CFStringCompare(scheme, CFSTR("file"), kCFCompareCaseInsensitive) != kCFCompareEqualTo;
    if (scheme) CFRelease(scheme);
    return other;
}
// ImageIO also loads http: and data: addresses. Their bytes are read once, checked, and only those bytes are decoded,
// so ImageIO never gets the address. NULL when nothing can be read.
static CFDataRef address_bytes(CFURLRef u) {
    CGDataProviderRef p = CGDataProviderCreateWithURL(u);
    if (p) {
        CFDataRef d = CGDataProviderCopyData(p);
        CGDataProviderRelease(p);
        return d;
    }
    // data: has no data provider; the CoreFoundation call below still reads it. Any other address without a provider cannot
    // be read, an error answer without a body for one. ImageIO returns NULL then, and that call would give no bytes instead.
    CFStringRef scheme = CFURLCopyScheme(u);
    bool in_url = scheme && CFStringCompare(scheme, CFSTR("data"), kCFCompareCaseInsensitive) == kCFCompareEqualTo;
    if (scheme) CFRelease(scheme);
    if (!in_url) return NULL;
    CFDataRef d = NULL;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    if (!CFURLCreateDataAndPropertiesFromResource(NULL, u, &d, NULL, NULL, NULL) && d) { CFRelease(d); d = NULL; }
#pragma clang diagnostic pop
    return d;
}
static CGImageSourceRef h_url(CFURLRef u, CFDictionaryRef o) {
    if (!is_address(u)) return hisn_imageio_bad_url(u) ? refused(o) : o_url(u, o);
    CFDataRef d = address_bytes(u);
    if (!d) return NULL;   // ImageIO's own answer for an address that it cannot read
    CGImageSourceRef s = h_data(d, o);
    CFRelease(d);
    return s;
}
// iOS 16.5 animates files only: for any other address it answers -50 (paramErr) and does nothing. Reading one here would
// contact the server, and ImageIO keeps a still picture given as bytes in memory. A later version might accept such an
// address; it is refused there too, because that has not been seen on a device.
static OSStatus h_anim_url(CFURLRef u, CFDictionaryRef o, CGImageSourceAnimationBlock b) {
    if (is_address(u)) return -50;
    return hisn_imageio_bad_url(u) ? kCGImageAnimationStatus_CorruptInputImage : o_anim_url(u, o, b);
}
static OSStatus h_anim_data(CFDataRef d, CFDictionaryRef o, CGImageSourceAnimationBlock b) {
    return bad_data(d) ? kCGImageAnimationStatus_CorruptInputImage : o_anim_data(d, o, b);
}
// Progressive downloads hand over the whole buffer again for every new chunk. Verifying it each time would cost O(n^2),
// and passing unverified chunks on would open a gap. So for WebP and TIFF the decoder is only given data that has been
// verified, at doubling sizes and at the end: the preview is coarser, the final image is the same.
// An app that never marks the image as complete keeps the last preview.
static struct { const void *src; CFIndex len; } seen[16];
static unsigned seen_next;
static os_unfair_lock seen_lock = OS_UNFAIR_LOCK_INIT;

static bool too_early(const void *src, CFIndex len) {
    bool early = false;
    int slot = -1;
    os_unfair_lock_lock(&seen_lock);
    for (int i = 0; i < 16; i++) if (seen[i].src == src) slot = i;
    if (slot < 0) { slot = (int)(seen_next++ % 16); seen[slot].src = src; }
    else early = len >= seen[slot].len && len / 2 < seen[slot].len;   // a reused address only delays a preview
    if (!early) seen[slot].len = len;
    os_unfair_lock_unlock(&seen_lock);
    return early;
}
static bool needs_check(CFDataRef d) {
    if (!d || CFGetTypeID(d) != CFDataGetTypeID() || CFDataGetLength(d) < 16) return false;
    hisn_type t = hisn_sniff(CFDataGetBytePtr(d), (size_t)CFDataGetLength(d));
    return t == HISN_T_WEBP || t == HISN_T_TIFF_DNG;
}
static void h_upd(CGImageSourceRef s, CFDataRef d, bool fin) {
    if (needs_check(d)) {
        if (!fin && too_early(s, CFDataGetLength(d))) return;
        // An unfinished file can look wrong only because it is cut off, so it is held back without being counted.
        if (bad_bytes(CFDataGetBytePtr(d), (size_t)CFDataGetLength(d), fin)) return;
    }
    o_upd(s, d, fin);
}
static void h_updp(CGImageSourceRef s, CGDataProviderRef p, bool fin) {
    CFStringRef t = s ? CGImageSourceGetType(s) : NULL;
    if (p && (!t || risky_type(t))) {
        CFDataRef d = CGDataProviderCopyData(p);
        bool bad = d ? bad_data(d) : counted(true);   // cannot be checked
        if (d) CFRelease(d);
        if (bad) return;
    }
    o_updp(s, p, fin);
}

static void hook(void *fn, void *rep, void **orig) {
    MSHookFunction(fn, rep, orig);
    if (*orig) hisn_imageio.hooks++;
}

void hisn_imageio_protect(const hisn_policy *p, bool allow_jp2) {
    if (p->media_types) hisn_imageio.types = restrict_types(allow_jp2);
    if (p->media_verify) {
        hook((void *)CGImageSourceCreateWithData, (void *)h_data, (void **)&o_data);
        if (!o_data) return;   // the others need it to answer for a rejected image
        hook((void *)CGImageSourceCreateWithURL, (void *)h_url, (void **)&o_url);
        hook((void *)CGImageSourceCreateWithDataProvider, (void *)h_prov, (void **)&o_prov);
        hook((void *)CGImageSourceUpdateData, (void *)h_upd, (void **)&o_upd);
        hook((void *)CGImageSourceUpdateDataProvider, (void *)h_updp, (void **)&o_updp);
        hook((void *)CGAnimateImageAtURLWithBlock, (void *)h_anim_url, (void **)&o_anim_url);
        hook((void *)CGAnimateImageDataWithBlock, (void *)h_anim_data, (void **)&o_anim_data);
    }
}
