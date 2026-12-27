// CVE-2026-86950: a glyph with extremely distant points makes CoreGraphics write outside its bitmap buffer.
//
// CoreGraphics converts every point of a glyph to a 32-bit number, 4096 steps per pixel. Two functions do this in
// different ways: for a point more than 524288 pixels away one keeps the largest number and the other wraps around.
// The size of the glyph then comes out too small and drawing goes past the end of the buffer. Apple's fix limits
// every point to about 262143 pixels. The author found the same two conversions in the CoreGraphics of iOS 16.5;
// no record of that check is in the repository.
//
// This patch checks the outline before CoreGraphics does. A real glyph that is cached as a bitmap is at most a few
// hundred pixels wide, so an outline with a point beyond 65536 pixels, or with one that is not a number, is replaced
// by an empty outline. CoreGraphics then creates an empty bitmap on its normal path, as it does for a space.
// The cause was published by Calif ("The Great Glyph Grift"); this is an independent patch.
#include "fix.h"
#include <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <math.h>
#include <substrate.h>

#define FAR 65536.0

// Only the outline matters here. All other registers and the first 64 bytes on the stack are passed on as they came, so
// the hook does not depend on how many arguments an iOS version really uses.
#define REST uintptr_t a, uintptr_t b, uintptr_t c, uintptr_t d, uintptr_t e, uintptr_t f, uintptr_t g, double p, double q, double r, double s, double t, double u, double v, double w, \
    uint64_t s0, uint64_t s1, uint64_t s2, uint64_t s3, uint64_t s4, uint64_t s5, uint64_t s6, uint64_t s7
#define PASS a, b, c, d, e, f, g, p, q, r, s, t, u, v, w, s0, s1, s2, s3, s4, s5, s6, s7
typedef void *(*create_fn)(CGPathRef, REST);
static create_fn orig;

// Found at run time: linking CoreGraphics would load it into every daemon.
static __typeof__(CGPathApply) *path_apply;
static __typeof__(CGPathCreateMutable) *path_create;
static __typeof__(CGPathRelease) *path_release;

static void look(void *info, const CGPathElement *e) {
    static const int points[] = {1, 1, 2, 3, 0};   // move, line, quadratic curve, cubic curve, close
    bool *bad = info;
    if (*bad || (unsigned)e->type > 4) return;
    for (int i = 0; i < points[e->type]; i++)
        if (!(fabs(e->points[i].x) <= FAR && fabs(e->points[i].y) <= FAR)) *bad = true;   // also true for NaN
}

static void *create(CGPathRef path, REST) {
    bool bad = false;
    if (path) path_apply(path, &bad, look);
    if (!bad) return orig(path, PASS);
    hisn_fix_refused(HISN_FIX_GLYPH);
    CGMutablePathRef empty = path_create();
    void *made = empty ? orig(empty, PASS) : NULL;
    if (empty) path_release(empty);
    return made;
}

static bool install(void) {
    void *f = dlsym(RTLD_DEFAULT, "CGGlyphBitmapCreateWithPathAndDilation");
    path_apply = (__typeof__(path_apply))dlsym(RTLD_DEFAULT, "CGPathApply");
    path_create = (__typeof__(path_create))dlsym(RTLD_DEFAULT, "CGPathCreateMutable");
    path_release = (__typeof__(path_release))dlsym(RTLD_DEFAULT, "CGPathRelease");
    if (f && path_apply && path_create && path_release) MSHookFunction(f, (void *)create, (void **)&orig);
    return orig != NULL;
}

const hisn_fix hisn_fix_GLYPH = {"/CoreGraphics.framework/CoreGraphics", hisn_fix_in_bundle, install, false};   // system services do not draw untrusted text
