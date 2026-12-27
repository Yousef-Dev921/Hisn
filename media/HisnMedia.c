// HisnMedia: runs only in the few processes listed in HisnMedia.plist, which decode untrusted images.
// SpringBoard, Photos, Camera and Files are deliberately not touched: they need RAW and KTX files.
#include "../shared/hisn_imageio.h"
#include <CoreFoundation/CoreFoundation.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <string.h>
#include <time.h>

__attribute__((used, visibility("default"))) volatile char hisn_media_state[112] = "HISNMED1:";

// iMessage attachments. imagent asks IMTranscoderAgent for a preview without any tap by the user, and this one method
// picks who makes it: an image, a movie, a Wallet pass... For anything unknown it returns IMPreviewGenerator, which makes
// no preview, so a rejected file is treated like a zip file: it still arrives and can be opened manually.
static Class (*o_pick)(id, SEL, CFURLRef);
static Class c_none, c_rare[3];
static bool check_files;   // media.verify

static Class h_pick(id self, SEL cmd, CFURLRef url) {
    Class c = o_pick(self, cmd, url);
    for (int i = 0; i < 3; i++) if (c && c == c_rare[i]) return c_none;
    return c && c != c_none && check_files && hisn_imageio_bad_url(url) ? c_none : c;
}

static int guard_previews(const hisn_policy *p) {
    Class m = objc_getClass("IMPreviewGeneratorManager");
    Method pick = m ? class_getInstanceMethod(m, sel_registerName("_previewGeneratorClassForSourceURL:")) : NULL;
    const char *enc = pick ? method_getTypeEncoding(pick) : NULL;
    c_none = objc_getClass("IMPreviewGenerator");
    if (!c_none || !enc || strcmp(enc, "#24@0:8@16")) return -1;
    check_files = p->media_verify;
    if (!p->msg_rare) {
        c_rare[0] = objc_getClass("IMPassPreviewGenerator");
        c_rare[1] = objc_getClass("IMWatchfacePreviewGenerator");
        c_rare[2] = objc_getClass("IMOrderPreviewGenerator");
    }
    o_pick = (Class (*)(id, SEL, CFURLRef))method_setImplementation(pick, (IMP)h_pick);
    return p->msg_rare ? 1 : c_rare[0] ? 2 : -2; // watch faces and orders do not exist in every version
}

__attribute__((constructor)) static void hisn_media_init(void) {
    uint64_t t0 = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    hisn_policy p;
    char id[256] = "", msg[24] = "";
    if (!hisn_policy_load(&p)) return;
    CFBundleRef b = CFBundleGetMainBundle();
    CFStringRef s = b ? CFBundleGetIdentifier(b) : NULL;
    if (s) CFStringGetCString(s, id, sizeof id, kCFStringEncodingUTF8);
    if (hisn_policy_excluded(&p, id)) return;
    // Apple's attachment service sets its own allow-list at the start of main() and exits if that fails, which it does
    // if a list was already set: attachments would lose their previews. Leave the list to it and keep the structure checks.
    bool transcoder = strcmp(id, "com.apple.imtranscoding.IMTranscoderAgent") == 0;
    if (transcoder) p.media_types = false;
    hisn_imageio_protect(&p, false);
    if (transcoder) {
        hisn_imageio.types = 2;
        if (p.media_verify || !p.msg_rare) snprintf(msg, sizeof msg, "msg=%d;", guard_previews(&p));
    }
    snprintf((char *)hisn_media_state + 9, sizeof hisn_media_state - 9, "types=%d;hooks=%d;%spolicy=%s;us=%llu",
             hisn_imageio.types, hisn_imageio.hooks, msg, p.from_file ? "file" : "default", (clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - t0) / 1000);
}
