// Flaws in the code that reads 3D models (Model I/O, RealityKit, ARKit): dozens over the years, most without a public cause.
//
// iOS itself opens 3D models from messages, mail, web pages and files in two places only: the Quick Look extensions
// ASVAssetThumbnail (small pictures) and ASVAssetViewer (3D and AR view). Everything behind them, including the helper
// that converts models, works for these two. This fix answers their requests with "not supported" before the file is
// opened; Quick Look then shows a plain icon with the file's name. Files stay untouched and can still be shared or opened
// in an app that reads 3D models by itself; such apps are not protected. On from level 2.
#include "fix.h"
#include <CoreFoundation/CoreFoundation.h>
#include <objc/runtime.h>
#include <string.h>

static CFErrorRef unsupported(void) { return CFErrorCreate(NULL, CFSTR("NSCocoaErrorDomain"), 3328, NULL); }   // NSFeatureUnsupportedError

static void thumbnail(id self, SEL cmd, id request, void (^done)(id, CFErrorRef)) {
    (void)self; (void)cmd; (void)request;
    hisn_fix_refused(HISN_FIX_MODEL);
    CFErrorRef e = unsupported();
    if (done) done(NULL, e);
    if (e) CFRelease(e);
}

static void preview(id self, SEL cmd, id url, void (^done)(CFErrorRef)) {
    (void)self; (void)cmd; (void)url;
    hisn_fix_refused(HISN_FIX_MODEL);
    CFErrorRef e = unsupported();
    if (done) done(e);
    if (e) CFRelease(e);
}

static bool replace(const char *class_name, const char *method, IMP with) {
    Method m = hisn_fix_method(class_name, false, method, "v32@0:8@16@?24");
    if (m) class_replaceMethod(objc_getClass(class_name), method_getName(m), with, method_getTypeEncoding(m));   // only for this class, not a shared parent
    return m != NULL;
}

static bool here(void) { return strncmp(hisn_fix_program(), "ASVAsset", 8) == 0; }

static bool install(void) {
    if (strcmp(hisn_fix_program(), "ASVAssetThumbnail") == 0)
        return replace("ASVAssetThumbnail.ThumbnailProvider", "provideThumbnailForFileRequest:completionHandler:", (IMP)thumbnail);
    return replace("AssetViewer.PreviewViewController", "preparePreviewOfFileAtURL:completionHandler:", (IMP)preview);
}

const hisn_fix hisn_fix_MODEL = {"/AssetViewer.framework/AssetViewer", here, install, true};
