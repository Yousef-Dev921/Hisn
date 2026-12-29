// Usage: test check|speed <corpus> | test fuzz <corpus> <seed> <seconds>
// HISN_REAL=<folder> adds real camera DNG / TIFF files to every mode.
#include "../../shared/hisn_verify.h"
#include <ftw.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#ifdef HAVE_WEBP
#include <webp/decode.h>
#endif

static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return (double)t.tv_sec + (double)t.tv_nsec / 1e9; }
// processor time of this thread: unlike the clock on the wall, it does not grow while other programs have the processor
static double cpu(void) { struct timespec t; clock_gettime(CLOCK_THREAD_CPUTIME_ID, &t); return (double)t.tv_sec + (double)t.tv_nsec / 1e9; }
static int failures;
#define CHECK(c, ...) do { if (!(c)) { failures++; printf("FAIL: " __VA_ARGS__); putchar('\n'); } } while (0)

typedef struct { char path[600]; uint8_t *d; size_t n; } file_t;
static file_t *files; static size_t nfiles, cap; static size_t max_load = 400u << 20; static bool head_only;
static int add(const char *p, const struct stat *st, int type) {
    if (type != FTW_F || st->st_size < 4 || (!head_only && (size_t)st->st_size > max_load) || strlen(p) > 590) return 0;
    FILE *f = fopen(p, "rb");
    if (!f) return 0;
    if (nfiles == cap) files = realloc(files, (cap = cap ? cap * 2 : 256) * sizeof *files);
    file_t *x = &files[nfiles];
    strcpy(x->path, p);
    size_t n = (size_t)st->st_size < max_load ? (size_t)st->st_size : max_load;
    x->d = malloc(n);
    x->n = fread(x->d, 1, n, f);
    fclose(f);
    nfiles++;
    return 0;
}
static bool is_font(const file_t *f) { hisn_type t = hisn_sniff(f->d, f->n); return t >= HISN_T_TTF && t <= HISN_T_WOFF2; }

// ---- hand-made structural samples: headers only, no pixel data
typedef struct { uint8_t b[4096]; size_t bit; } bw;
static void put(bw *w, unsigned v, unsigned n) { for (unsigned i = 0; i < n; i++, w->bit++) if (v >> i & 1) w->b[w->bit >> 3] |= (uint8_t)(1u << (w->bit & 7)); }
static void simple(bw *w, unsigned s) { put(w, 1, 1); put(w, 0, 1); put(w, 1, 1); put(w, s, 8); }
static void group(bw *w, unsigned green) { simple(w, green); for (int i = 0; i < 4; i++) simple(w, 0); }
// Normal code whose 256+ symbols all get length `len` (len = 8 over 280 symbols is over-subscribed).
static void flat(bw *w, unsigned len, unsigned max) {
    static const uint8_t pos[16] = {2, 3, 4, 5, 6, 7, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18};
    unsigned n = pos[len] + 1u;
    put(w, 0, 1); put(w, n - 4, 4);
    for (unsigned i = 0; i < n; i++) put(w, i == pos[len], 3);
    put(w, max != 0, 1);
    if (max) { put(w, 4, 3); put(w, max - 2, 10); }
}
static void vp8l(bw *w, unsigned x, unsigned y) { put(w, 0x2F, 8); put(w, x - 1, 14); put(w, y - 1, 14); put(w, 0, 4); }
static void le(uint8_t *p, size_t v, int n) { while (n--) { *p++ = (uint8_t)v; v >>= 8; } }
static size_t chunk(uint8_t *o, const char *t, const void *d, size_t n) { memcpy(o, t, 4); le(o + 4, n, 4); memcpy(o + 8, d, n); return 8 + n + (n & 1); }
static size_t riff(uint8_t *o, size_t body) { memcpy(o, "RIFF", 4); le(o + 4, body + 4, 4); memcpy(o + 8, "WEBP", 4); return body + 12; }

// where: 0 main code, 1 third meta group, 2 predictor sub-image, 3 code-length code
static void body(bw *w, int where, unsigned len, unsigned max) {
    if (where == 2) { put(w, 1, 1); put(w, 0, 2); put(w, 0, 3); put(w, 0, 1); flat(w, len, max); }
    else {
        put(w, 0, 1); put(w, 0, 1);
        if (where == 1) {
            put(w, 1, 1); put(w, 0, 3); put(w, 0, 1); group(w, 2);
            group(w, 0); group(w, 0);
        } else put(w, 0, 1);
        if (where == 3) { put(w, 0, 1); put(w, 0, 4); for (int i = 0; i < 4; i++) put(w, 1, 3); }
        else flat(w, len, max);
    }
    for (int i = 0; i < 4; i++) simple(w, 0);
    w->bit += 64;
}
static hisn_verdict webp(int kind, int where, unsigned len, unsigned max, size_t cut) {
    static uint8_t f[9000], fr[5000]; memset(f, 0, sizeof f); memset(fr, 0, sizeof fr);
    bw w = {.bit = 0}; size_t o = 12;
    if (kind == 1) put(&w, 1, 8); else vp8l(&w, 16, 16);
    body(&w, where, len, max);
    size_t n = (w.bit + 7) / 8;
    if (cut) n = cut;
    if (kind == 0) o += chunk(f + o, "VP8L", w.b, n);
    if (kind) { uint8_t x[10] = {kind == 1 ? 0x10 : 2, 0, 0, 0, 15, 0, 0, 15, 0, 0}; o += chunk(f + o, "VP8X", x, 10); }
    if (kind == 1) { uint8_t v[10] = {0x10, 0, 0, 0x9D, 1, 0x2A, 16, 0, 16, 0}; o += chunk(f + o, "ALPH", w.b, n); o += chunk(f + o, "VP8 ", v, 10); }
    if (kind == 2) { fr[6] = fr[9] = 15; size_t k = 16 + chunk(fr + 16, "VP8L", w.b, n); o += chunk(f + o, "ANMF", fr, k); }
    return hisn_verify_image(f, riff(f, o - 12));
}
static void ent(uint8_t *p, bool be, unsigned id, unsigned type, unsigned v) {
    uint8_t e[12] = {0};
    if (be) { e[0] = (uint8_t)(id >> 8); e[1] = (uint8_t)id; e[3] = (uint8_t)type; e[7] = 1; if (type == 3) { e[8] = (uint8_t)(v >> 8); e[9] = (uint8_t)v; } else { e[10] = (uint8_t)(v >> 8); e[11] = (uint8_t)v; } }
    else { le(e, id, 2); le(e + 2, type, 2); le(e + 4, 1, 4); le(e + 8, v, 4); }
    memcpy(p, e, 12);
}
static uint8_t dng_bytes[256];
static hisn_verdict dng(bool be, bool sub, unsigned comp, unsigned spp, unsigned sof, unsigned planar, size_t cut) {
    uint8_t *f = dng_bytes; size_t at = 8; memset(f, 0, sizeof dng_bytes);
    memcpy(f, be ? "MM\0*\0\0\0\x08" : "II*\0\x08\0\0\0", 8);
    if (sub) { f[at + be] = 1; ent(f + at + 2, be, 330, 4, 40); at = 40; }
    f[at + be] = 4;
    ent(f + at + 2, be, 259, 3, comp); ent(f + at + 14, be, 277, 3, spp);
    ent(f + at + 26, be, 284, 3, planar); ent(f + at + 38, be, 324, 4, 200);
    const uint8_t j[] = {0xFF, 0xD8, 0xFF, 0xC4, 0, 4, 0, 0, 0xFF, 0xC3, 0, 11, 14, 0, 8, 0, 8, (uint8_t)sof, 0, 0x11, 0};
    memcpy(f + 200, j, sizeof j);
    return hisn_verify_image(f, cut ? cut : sizeof dng_bytes);
}
// 280 literals of one bit each, all "length 8" (over-subscribed). `n` code-length entries shift the bit position, so that
// for one of eight values the file ends exactly before the last literal, which libwebp still accepts.
static void cut_code(void) {
    for (unsigned n = 12; n < 20; n++) {
        bw w = {.bit = 0}; vp8l(&w, 16, 16); put(&w, 0, 3); put(&w, 0, 1); put(&w, n - 4, 4);
        for (unsigned i = 0; i < n; i++) put(&w, i == 10 || i == 11, 3);
        put(&w, 0, 1);
        size_t last = w.bit + 279;
        for (int i = 0; i < 280; i++) put(&w, 1, 1);
        for (size_t cut = 8; cut * 8 <= last + 16; cut++) {
            uint8_t f[200] = {0}; size_t o = 12 + chunk(f + 12, "VP8L", w.b, cut);
            hisn_verdict want = (cut + (cut & 1)) * 8 >= last ? HISN_REJECT_WEBP_HUFFMAN : HISN_OK;
            CHECK(hisn_verify_image(f, riff(f, o - 12)) == want, "code cut after %zu bytes, last literal at bit %zu", cut, last);
        }
    }
}
// where: 0 fpgm, 1 prep, 2 simple glyph, 3 composite glyph; ttc wraps it in a collection
static hisn_verdict font(int where, const uint8_t *prog, size_t n, bool ttc) {
    uint8_t f[600] = {0}; size_t b = ttc ? 16 : 0, dir = b + 12;
    if (ttc) { memcpy(f, "ttcf\0\1\0\0\0\0\0\1\0\0\0\x10", 16); }
    memcpy(f + b, "\0\1\0\0\0\5", 6);
    static const char *t[5] = {"fpgm", "glyf", "head", "loca", "maxp"}; const size_t off[5] = {200, 300, 400, 460, 480}, len[5] = {60, 80, 54, 4, 6};
    for (int i = 0; i < 5; i++, dir += 16) { memcpy(f + dir, i || where != 1 ? t[i] : "prep", 4); f[dir + 10] = (uint8_t)(off[i] >> 8); f[dir + 11] = (uint8_t)off[i]; f[dir + 15] = (uint8_t)len[i]; }
    f[463] = 40; f[485] = 1;
    if (where < 2) memcpy(f + 200, prog, n);
    else if (where == 2) { f[301] = 1; f[313] = (uint8_t)n; memcpy(f + 314, prog, n); }
    else { f[300] = f[301] = 0xFF; f[310] = 1; f[317] = (uint8_t)n; memcpy(f + 318, prog, n); }
    return hisn_verify_font(f, sizeof f);
}
static void structural(void) {
    int n = 0;
    for (int kind = 0; kind < 3; kind++) {
        for (int where = 0; where < 4; where++) {
            CHECK(webp(kind, where, 8, 0, 0) == HISN_REJECT_WEBP_HUFFMAN, "webp kind %d where %d oversubscribed", kind, where); n++;
            if (where < 3) { CHECK(webp(kind, where, 9, 0, 0) == HISN_REJECT_WEBP_HUFFMAN, "webp kind %d where %d incomplete", kind, where); n++;
                CHECK(webp(kind, where, 8, 256, 0) == HISN_OK, "webp kind %d where %d valid flat code", kind, where); n++; }
            CHECK(webp(kind, where, 8, 0, kind == 1 ? 3 : 6) == HISN_OK, "webp kind %d where %d truncated", kind, where); n++;
        }
    }
    for (int be = 0; be < 2; be++) for (int sub = 0; sub < 2; sub++) {
        CHECK(dng(be, sub, 7, 2, 1, 1, 0) == HISN_REJECT_DNG_COMPONENTS, "dng 2>1 be=%d sub=%d", be, sub);
        CHECK(dng(be, sub, 7, 3, 2, 1, 0) == HISN_REJECT_DNG_COMPONENTS, "dng 3>2");
        CHECK(dng(be, sub, 7, 1, 2, 1, 0) == HISN_OK, "dng packed CFA must pass");
        CHECK(dng(be, sub, 7, 3, 3, 1, 0) == HISN_OK, "dng linear must pass");
        CHECK(dng(be, sub, 1, 2, 1, 1, 0) == HISN_OK, "dng uncompressed must pass");
        CHECK(dng(be, sub, 7, 3, 1, 2, 0) == HISN_REJECT_DNG_COMPONENTS, "PlanarConfiguration does not excuse a mismatch");
        CHECK(dng(be, sub, 7, 2, 1, 1, 212) == HISN_OK, "dng truncated must pass"); n += 7;
        for (unsigned a = 1; a < 4; a += 2) {  // two SOF3 segments: the decoder uses the last one
            const uint8_t second[] = {0xFF, 0xC3, 0, 11, 14, 0, 8, 0, 8, (uint8_t)(4 - a), 0, 0x11, 0};
            dng(be, sub, 7, 3, a, 1, 0); memcpy(dng_bytes + 221, second, sizeof second);
            CHECK(hisn_verify_image(dng_bytes, sizeof dng_bytes) == HISN_REJECT_DNG_COMPONENTS, "dng with SOF3 %u then %u", a, 4 - a); n++;
        }
        for (int i = 0; i < 2; i++) {  // a segment that does not lower the count must not hide a later SOF3 that does
            const uint8_t more[] = {0xFF, i ? 0xC0 : 0xC3, 0, 11, 14, 0, 8, 0, 8, 3, 0, 0x11, 0,
                                    0xFF, 0xC3, 0, 11, 14, 0, 8, 0, 8, 1, 0, 0x11, 0};
            dng(be, sub, 7, 3, 3, 1, 0); memcpy(dng_bytes + 221, more, sizeof more);
            CHECK(hisn_verify_image(dng_bytes, sizeof dng_bytes) == HISN_REJECT_DNG_COMPONENTS, "dng with SOF3 3, SOF%d, SOF3 1", i ? 0 : 3); n++;
        }
    }
    const uint8_t bad1[] = {0xB0, 1, 0x8F}, bad2[] = {0x40, 2, 0x8F, 0x90, 0x90}, bad3[] = {0xB8, 0x8F, 0x90, 0x41, 1, 0x8F, 0x8F, 0x8F};
    const uint8_t ok1[] = {0xB1, 0x8F, 0x90, 0x2D}, ok2[] = {0x40, 3, 0x8F, 0x90, 0x8F, 0x2D}, ok3[] = {0xB9, 0x8F, 0x90, 0x90, 0x8F, 0x41, 1, 0x8F, 0x90, 0x2D};
    for (int w = 0; w < 4; w++) for (int c = 0; c < 2; c++) {
        CHECK(font(w, bad1, sizeof bad1, c) && font(w, bad2, sizeof bad2, c) && font(w, bad3, sizeof bad3, c), "font adjust where %d ttc %d", w, c);
        CHECK(!font(w, ok1, sizeof ok1, c) && !font(w, ok2, sizeof ok2, c) && !font(w, ok3, sizeof ok3, c), "font push data where %d ttc %d", w, c); n += 6;
    }
    cut_code();
    printf("structural cases: %d\n", n);
}

static uint64_t rs = 88172645463325252ull; static uint32_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return (uint32_t)(rs >> 16); }

// ---- work limits: a limit may only ever reject, and never slowly
#define BIG (64u << 20)
static uint8_t *big; static bool timed; static double worst_ms;
static void be(size_t o, size_t v, int n) { while (n--) { big[o + (size_t)n] = (uint8_t)v; v >>= 8; } }
static void bent(size_t o, unsigned id, unsigned type, size_t count, size_t v) { be(o, id, 2); be(o + 2, type, 2); be(o + 4, count, 4); be(o + 8, type == 3 ? v << 16 : v, 4); }
static void fresh(size_t n) { memset(big, 0, n); memcpy(big, "MM\0*\0\0\0\x08", 8); }
static void bad_ifd(size_t o, size_t count, size_t tiles) { be(o, 3, 2); bent(o + 2, 259, 3, 1, 7); bent(o + 14, 277, 3, 1, 2); bent(o + 26, 273, 4, count, tiles); }
static size_t jpeg1(size_t o) { static const uint8_t j[] = {0xFF, 0xC3, 0, 11, 14, 0, 8, 0, 8, 1, 0, 0x11, 0}; memcpy(big + o, j, sizeof j); return o + sizeof j; }
enum { ANY_REJECT = -1, ANY = -2 };
static void expect(const char *name, size_t n, int want) {
    uint8_t *d = malloc(n); memcpy(d, big, n);
    double a = cpu(); hisn_verdict v = hisn_verify_image(d, n); a = (cpu() - a) * 1e3;
    free(d);
    if (a > worst_ms) worst_ms = a;
    CHECK(want == ANY || (want == ANY_REJECT ? v != HISN_OK : (int)v == want), "%s: verdict %s", name, hisn_verdict_name(v));
    CHECK(a < (timed ? 500 : 5000), "%s: took %.0f ms", name, a);  // room for a slower processor; a blow-up takes seconds
    printf("  %-44s %9zu bytes  %-14s %7.2f ms\n", name, n, hisn_verdict_name(v), a);
}
static void bput(size_t at, size_t *bit, unsigned v, unsigned n) { for (unsigned i = 0; i < n; i++, ++*bit) { uint8_t *p = big + at + (*bit >> 3), m = (uint8_t)(1u << (*bit & 7)); *p = v >> i & 1 ? *p | m : *p & (uint8_t)~m; } }
static void two(size_t at, size_t *bit, unsigned a, unsigned b) { bput(at, bit, 7, 3); bput(at, bit, a, 8); bput(at, bit, b, 8); }
// Any set of code lengths: a flat 4-bit code-length code over 0..15, then one entry per symbol.
static void lengths(size_t at, size_t *bit, const uint8_t *len, unsigned n) {
    bput(at, bit, 0, 1); bput(at, bit, 15, 4);
    for (int i = 0; i < 19; i++) bput(at, bit, i == 0 || i == 1 || i == 8 ? 0 : 4, 3);  // not 17, 18, 16
    bput(at, bit, 1, 1); bput(at, bit, 4, 3); bput(at, bit, n - 2, 10);
    for (unsigned i = 0; i < n; i++) for (int k = 3; k >= 0; k--) bput(at, bit, len[i] >> k & 1, 1);
}
static size_t frame_head(size_t o, unsigned w, unsigned h) {  // ANMF + VP8L; returns the bitstream start
    memset(big + o, 0, 37); memcpy(big + o, "ANMF", 4); le(big + o + 14, w - 1, 3); le(big + o + 17, h - 1, 3);
    memcpy(big + o + 24, "VP8L", 4); big[o + 32] = 0x2F; le(big + o + 33, (w - 1) | (h - 1) << 14, 4);
    return o + 37;
}
static size_t frame_end(size_t o, size_t bits) { size_t n = 5 + (bits + 7) / 8; n += n & 1; le(big + o + 28, n, 4); le(big + o + 4, n + 24, 4); return o + 32 + n; }
static size_t bad_frame(size_t o) {
    bw w = {.bit = 0}; body(&w, 0, 8, 0); size_t at = frame_head(o, 16, 16); memcpy(big + at, w.b, (w.bit + 7) / 8); return frame_end(o, w.bit);
}
static void noise(size_t from, size_t to) { for (size_t i = from; i + 4 <= to; i += 4) { uint32_t v = rnd(); memcpy(big + i, &v, 4); } }
static void limits(void) {
    size_t o, b, n; char name[64];
    big = malloc(BIG + 65536);
    // CVE-2025-43300 shape hidden behind padding
    static const int coms[] = {0, 255, 256, 5000};
    for (int c = 0; c < 4; c++) for (int style = 0; style < 3; style++) {  // COM segments, fill bytes, garbage
        fresh(65536); bad_ifd(8, 1, 512); be(512, 0xFFD8, 2); o = 514;
        for (int i = 0; i < coms[c]; i++) { if (style == 0) { be(o, 0xFFFE0002, 4); o += 4; } else big[o++] = style == 1 ? 0xFF : 0x20; }
        jpeg1(o); snprintf(name, sizeof name, "%d x %s before SOF3", coms[c], style == 0 ? "COM" : style == 1 ? "fill" : "garbage");
        expect(name, 65536, HISN_REJECT_DNG_COMPONENTS);
    }
    static const unsigned dead[] = {1000, 65536, 400000, 2000000};
    for (int c = 0; c < 4; c++) {
        fresh(9 << 20); bad_ifd(8, dead[c] + 1, 1024); memset(big + 1024, 0xFF, 4 * (size_t)dead[c]);
        be(1024 + 4 * (size_t)dead[c], 0x8F0000, 4); be(0x8F0000, 0xFFD8, 2); jpeg1(0x8F0002);
        snprintf(name, sizeof name, "bad tile after %u dead", dead[c]); expect(name, 9 << 20, c < 3 ? HISN_REJECT_DNG_COMPONENTS : ANY_REJECT);
    }
    static const unsigned subs[] = {1, 255, 256, 1022, 1023, 5000};
    for (int c = 0; c < 6; c++) {
        fresh(400000); be(8, 1, 2); bent(10, 330, 4, subs[c] + 1, 1024);
        for (unsigned i = 0; i < subs[c]; i++) be(1024 + 4 * i, 100000 + 16 * i, 4);
        be(1024 + 4 * subs[c], 300000, 4); bad_ifd(300000, 1, 310000); be(310000, 0xFFD8, 2); jpeg1(310002);
        snprintf(name, sizeof name, "bad SubIFD after %u dummies", subs[c]); expect(name, 400000, c < 4 ? HISN_REJECT_DNG_COMPONENTS : ANY_REJECT);
    }
    fresh(1 << 20); be(8, 60003, 2); bad_ifd(10 + 12 * 60000 - 2, 1, 900000); be(8 + 12 * 60000, 0, 2);
    for (int i = 0; i < 60000; i++) bent(10 + 12 * (size_t)i, 40000, 3, 1, 0);
    be(900000, 0xFFD8, 2); jpeg1(900002); expect("bad tags after 60000 entries", 1 << 20, HISN_REJECT_DNG_COMPONENTS);
    fresh(4096); for (int i = 0; i < 100; i++) be(8 + 6 * (size_t)i + 2, 8 + 6 * (size_t)(i + 1), 4);
    be(608 + 38, 0, 4); bad_ifd(608, 1, 2048); be(2048, 0xFFD8, 2); jpeg1(2050); expect("bad 101st page", 4096, HISN_REJECT_DNG_COMPONENTS);
    fresh(4096); bad_ifd(8, 1, 2048); be(8, 4, 2); bent(46, 284, 3, 1, 1); bent(34, 273, 4, 1, 2048); be(58, 0, 4);
    be(2048, 0xFFD8, 2); jpeg1(2050); expect("PlanarConfiguration 1", 4096, HISN_REJECT_DNG_COMPONENTS);
    fresh(80000); for (int i = 0; i < 10000; i++) be(8 + 6 * (size_t)i + 2, i == 9999 ? 8 + 6 * 7000 : 8 + 6 * (size_t)(i + 1), 4);
    expect("10000 pages, chain loops back", 80000, HISN_OK);
    // the 57 KB hang: overlapping IFDs x SubIFD entries x values
    size_t B = 0x1402, N = 4096 + 256; n = B + 2 + 12 * N + 16; fresh(n); be(4, B, 4); be(B, 4096, 2);
    for (size_t i = 0; i < N; i++) bent(B + 2 + 12 * i, 330, 4, 256, 0x1000);
    for (size_t i = 0; i < 256; i++) be(0x1000 + 4 * i, B + 12 * (i < 255 ? i : 254), 4);
    expect("SubIFD bomb", n, HISN_REJECT_LIMITS);

    // 64 MB inputs that miss the cache on every step
    n = BIG; memset(big, 0, n);
    for (o = 0; o < n; o += 16) { be(o, 0xFFD8, 2); be(o + 2, 0xFFFE2000, 4); be(o + 6, 0xFFFE2000, 4); be(o + 4 + 8, 0xFFFE2000, 4); }
    memcpy(big, "MM\0*\0\0\0\x08", 8); bad_ifd(8, 4000000, 1024); be(46, 0, 4);
    for (size_t i = 0; i < 4000000; i++) be(1024 + 4 * i, 17000000 + 16 * (rnd() % 2900000), 4);
    expect("random tiles, long segment chains", n, HISN_REJECT_LIMITS);
    for (o = 17000000 - 17000000 % 16; o < n; o += 16) memset(big + o + 2, 0, 14);
    expect("random tiles, garbage", n, HISN_REJECT_LIMITS);
    fresh(n); { size_t at = 8, cells = n / 16; for (size_t i = 0; i < 2000000; i++) { size_t nx = 16 * (1 + rnd() % (cells - 2)); be(at + 2, nx, 4); at = nx; } }
    expect("random page chain", n, ANY);
    fresh(n); bad_ifd(8, 1000, 1024); for (size_t i = 0; i < 1000; i++) be(1024 + 4 * i, 8192, 4);
    memset(big + 8192, 0xFF, n - 8192); big[8193] = 0xD8; expect("64 MB of fill bytes", n, HISN_REJECT_LIMITS);

    // WebP: later frames may not hide behind expensive earlier ones
    memset(big, 0, 1 << 20); o = 12;
    for (int i = 0; i < 400; i++) { size_t at = frame_head(o, 512, 512); b = 0; bput(at, &b, 0, 3); for (int k = 0; k < 5; k++) bput(at, &b, 1, 4); o = frame_end(o, b); }
    n = o; riff(big, n - 12); expect("400 plain frames", n, HISN_OK);
    o = bad_frame(o); riff(big, o - 12); expect("bad frame after 400 good ones", o, HISN_REJECT_WEBP_HUFFMAN);
    for (int deep = 0; deep < 2; deep++) {
        noise(12, BIG); o = 12;
        while (o + (10u << 20) < BIG) {
            size_t at = frame_head(o, 16384, 16384); b = 0; bput(at, &b, 1, 1); bput(at, &b, 0, 5); bput(at, &b, 0, 1);
            uint8_t len[16]; for (int i = 0; i < 16; i++) len[i] = (uint8_t)(i < 15 ? i + 1 : 15);
            for (int k = 0; k < 4; k++) { if (deep) lengths(at, &b, len, 16); else two(at, &b, 0, 1); }
            bput(at, &b, 1, 4); if (deep) memset(big + at + b / 8 + 1, 0xFF, 9u << 20);
            o = frame_end(o, 9u << 23);
        }
        o = bad_frame(o); riff(big, o - 12); expect(deep ? "huge maps, 15-bit codes, then bad frame" : "huge maps, then bad frame", o, ANY_REJECT);
    }
    for (int kind = 0; kind < 4; kind++) {  // small frames: table builds / simple groups / full groups / empty chunks
        memset(big, 0, BIG); o = 12;
        while (kind < 3 && o + 400000 < BIG) {
            size_t at = frame_head(o, 1, 1); b = 0;
            if (kind == 0) for (unsigned t = 0; t < 2; t++) { bput(at, &b, 1 | t << 1, 6); bput(at, &b, 1 | 11 << 1, 5); for (int k = 0; k < 5; k++) two(at, &b, 0, 1); bput(at, &b, 0, 4); }
            else { bput(at, &b, 0, 2); bput(at, &b, 1, 4); bput(at, &b, 0, 1); bput(at, &b, 5, 3); bput(at, &b, 255, 8); bput(at, &b, 5, 3); bput(at, &b, 255, 8); for (int k = 0; k < 3; k++) bput(at, &b, 1, 4);
                uint8_t len[16]; memset(len, 4, 16);
                for (int k = 0; k < (kind == 1 ? 500000 : 25000); k++) { if (kind == 1) bput(at, &b, 1, 4); else lengths(at, &b, len, 16); } }
            o = frame_end(o, b);
        }
        if (kind == 3) o = BIG;
        riff(big, o - 12);
        static const char *what[] = {"tiny frames, large tables", "simple code groups", "full code groups", "8M empty chunks"};
        expect(what[kind], o, ANY);
    }
    printf("slowest limit case: %.1f ms\n", worst_ms);
    free(big);
}

static bool oracle_accepts(const uint8_t *d, size_t n) {
#ifdef HAVE_WEBP
    int w, h;
    if (hisn_sniff(d, n) != HISN_T_WEBP || !WebPGetInfo(d, n, &w, &h) || (int64_t)w * h > 1 << 20) return false;
    uint8_t *px = WebPDecodeRGBA(d, n, &w, &h);
    WebPFree(px);
    return px != NULL;
#else
    (void)d; (void)n; return false;
#endif
}
static void seed_dngs(void) {
    for (int i = 0; i < 160; i++) {  // small headers: most mutations hit the parser
        dng(i & 1, i & 2, 7, 1 + (unsigned)(i >> 2) % 4, 1 + (unsigned)(i >> 4) % 4, 1 + (i % 5 == 0), 0);
        if (nfiles == cap) files = realloc(files, (cap = cap ? cap * 2 : 256) * sizeof *files);
        file_t *x = &files[nfiles++]; strcpy(x->path, "synthetic DNG"); x->n = sizeof dng_bytes; x->d = malloc(x->n); memcpy(x->d, dng_bytes, x->n);
    }
}
static void fuzz(uint64_t seed, double secs) {
    rs = seed * 0x9E3779B97F4A7C15ull | 1;
    double end = now() + secs; uint64_t it = 0, rejected = 0, oracle = 0, disagree = 0;
    while (now() < end) for (int r = 0; r < 64; r++, it++) {
        const file_t *f = &files[rnd() % nfiles];
        size_t n = rnd() % 4 ? f->n : 1 + rnd() % f->n;
        uint8_t *d = malloc(n); memcpy(d, f->d, n);  // exact size: ASan sees any over-read
        size_t span = rnd() % 3 ? (n < 256 ? n : 256) : n;
        for (unsigned k = rnd() % 8; k--;) {
            size_t at = rnd() % span;
            switch (rnd() % 4) { case 0: d[at] ^= (uint8_t)(1u << rnd() % 8); break; case 1: d[at] = (uint8_t)rnd(); break;
                case 2: d[at] = rnd() & 1 ? 0xFF : 0; break; default: { size_t c = 1 + rnd() % 16, s = rnd() % n; if (at + c <= n && s + c <= n) memmove(d + at, d + s, c); } }
        }
        double a = now(); hisn_verdict v = hisn_verify_image(d, n); a = (now() - a) * 1e3; if (a > worst_ms) worst_ms = a;
        hisn_verdict u = hisn_verify_font(d, n);
        rejected += v || u;
        if (v || (it & 15) == 0) {
            bool ok = oracle_accepts(d, n); oracle += ok;
            if (ok && v) disagree++;
        }
        free(d);
    }
    printf("fuzz seed %llu: %llu iterations, %llu rejected, %llu decoded by libwebp, %llu false positives, slowest %.1f ms\n",
           (unsigned long long)seed, (unsigned long long)it, (unsigned long long)rejected, (unsigned long long)oracle, (unsigned long long)disagree, worst_ms);
    if (disagree) failures++;
}

int main(int argc, char **argv) {
    if (argc < 3) return 2;
    bool fz = !strcmp(argv[1], "fuzz");
    if (fz) max_load = 300000;
    ftw(argv[2], add, 16);
    if (fz) {
        const char *extra = getenv("HISN_REAL");  // folder of real DNG/TIFF files; headers are enough here
        if (extra) { head_only = true; ftw(extra, add, 16); head_only = false; }
        seed_dngs();
        max_load = 200000; ftw("/System/Library/Fonts", add, 16);
        fuzz(strtoull(argv[3], NULL, 10), atof(argv[4]));
        return failures != 0;
    }
    if (getenv("HISN_REAL")) ftw(getenv("HISN_REAL"), add, 16);
    ftw("/System/Library/Fonts", add, 16); ftw("/Library/Fonts", add, 16);
    ftw("/System/Library/Desktop Pictures", add, 16);
    size_t types[64] = {0}, rejects = 0, prefixes = 0, held = 0; double worst[64] = {0}; const char *slow[64] = {0};
    for (size_t i = 0; i < nfiles; i++) {
        hisn_type t = hisn_sniff(files[i].d, files[i].n);
        double a = now();
        hisn_verdict v = is_font(&files[i]) ? hisn_verify_font(files[i].d, files[i].n) : hisn_verify_image(files[i].d, files[i].n);
        a = (now() - a) * 1e3;
        types[t]++;
        if (a >= worst[t]) { worst[t] = a; slow[t] = files[i].path; }
        if (v) { rejects++; CHECK(false, "benign file rejected (%s): %s", hisn_verdict_name(v), files[i].path); }
        if (!strcmp(argv[1], "check") && t == HISN_T_WEBP)  // progressive loading: almost every prefix passes, the rest is held back until more arrives
            for (size_t c = 1; c < files[i].n; c += 1 + files[i].n / 40) {
                uint8_t *p = malloc(c); memcpy(p, files[i].d, c);
                prefixes++; held += hisn_verify_image(p, c) != HISN_OK; free(p);
            }
    }
    printf("benign files: %zu, rejected: %zu\n", nfiles, rejects);
    if (prefixes) printf("cut WebP files: %zu, held back: %zu\n", prefixes, held);
    CHECK(held * 100 <= prefixes, "too many cut files are held back");
    for (int t = 0; t < 64; t++) if (types[t]) printf("  type %2d: %4zu files, slowest %.3f ms  %s\n", t, types[t], worst[t], slow[t]);
    structural();
    timed = !strcmp(argv[1], "speed"); limits();
    puts(failures ? "FAILED" : "PASSED");
    return failures != 0;
}
