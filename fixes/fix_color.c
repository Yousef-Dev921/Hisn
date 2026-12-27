// CVE-2024-23214: changing the color space of a WebGL drawing made the graphics process rebuild the drawing's memory at
// a moment when WebKit had not selected that drawing (iOS 16.4 to 16.7.4 and 17.0 to 17.2.1; WebKit commit 0023fa29b365).
//
// The graphics process loads no tweaks, so the request is not sent in the first place: WebGL keeps the normal color
// space (sRGB), as in every iOS before 16.4. All drawing works; only pages that request wide colors in WebGL get
// sRGB instead.
#include "fix.h"
#include <string.h>
#include <substrate.h>

static void (*orig)(void *context, const void *space);
static void keep_color_space(void *context, const void *space) { (void)context; (void)space; hisn_fix_refused(HISN_FIX_COLOR); }

static bool here(void) { return strncmp(hisn_fix_program(), "com.apple.WebKit.WebContent", 27) == 0; }

static bool install(void) {
    void *f = hisn_fix_symbol(HISN_SYM_SET_COLOR);
    if (f) MSHookFunction(f, (void *)keep_color_space, (void **)&orig);
    return orig != NULL;
}

const hisn_fix hisn_fix_COLOR = {"/WebCore.framework/WebCore", here, install, false};
