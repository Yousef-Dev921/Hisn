#include "hisn_verify.h"
#include <stdbool.h>
#include <string.h>

// ---------------------------------------------------------------- byte helpers
// Every accessor is bounds-checked; out-of-range reads yield false.
typedef struct { const uint8_t *p; size_t n; bool be; } buf_t;

static bool in_range(size_t n, uint64_t off, uint64_t len) { return off <= n && len <= n - off; }
static uint32_t le24(const uint8_t *p) { return (uint32_t)p[0] | (uint32_t)p[1] << 8 | (uint32_t)p[2] << 16; }
static uint32_t le32(const uint8_t *p) { return le24(p) | (uint32_t)p[3] << 24; }
static uint32_t be16(const uint8_t *p) { return (uint32_t)p[0] << 8 | p[1]; }
static uint32_t be32(const uint8_t *p) { return be16(p) << 16 | be16(p + 2); }

static bool rd(const buf_t *b, uint64_t off, unsigned len, uint64_t *out) {
    if (!in_range(b->n, off, len)) return false;
    const uint8_t *p = b->p + off;
    uint64_t v = 0;
    for (unsigned i = 0; i < len; i++) v = v << 8 | p[b->be ? i : len - 1 - i];
    *out = v;
    return true;
}

// ---------------------------------------------------------------- sniffing
static bool tag(const uint8_t *p, const char *s) { return memcmp(p, s, 4) == 0; }

hisn_type hisn_sniff(const uint8_t *d, size_t n) {
    if (!d || n < 4) return HISN_T_UNKNOWN;
    if (d[0] == 0xFF && d[1] == 0xD8 && d[2] == 0xFF) return HISN_T_JPEG;
    if (tag(d, "\x89PNG")) return HISN_T_PNG;
    if (tag(d, "GIF8")) return HISN_T_GIF;
    if (tag(d, "RIFF")) return n >= 12 && tag(d + 8, "WEBP") ? HISN_T_WEBP : HISN_T_UNKNOWN;
    if (!memcmp(d, "II*\0", 4) || !memcmp(d, "MM\0*", 4) ||
        !memcmp(d, "II+\0", 4) || !memcmp(d, "MM\0+", 4)) return HISN_T_TIFF_DNG;
    if (tag(d, "8BPS")) return HISN_T_PSD;
    if (!memcmp(d, "\x76\x2F\x31\x01", 4)) return HISN_T_EXR;
    if (tag(d, "%PDF")) return HISN_T_PDF;
    if (!memcmp(d, "\xFF\x4F\xFF\x51", 4)) return HISN_T_JP2;
    if (!memcmp(d, "\xABKTX", 4)) return HISN_T_KTX;
    if (!memcmp(d, "PVR\x03", 4) || !memcmp(d, "\x03RVP", 4)) return HISN_T_PVR;
    if (!memcmp(d, "\x13\xAB\xA1\x5C", 4)) return HISN_T_ASTC;
    if (!memcmp(d, "\0\1\0\0", 4) || tag(d, "true")) return HISN_T_TTF;
    if (tag(d, "OTTO") || tag(d, "typ1")) return HISN_T_OTF;
    if (tag(d, "ttcf")) return HISN_T_TTC;
    if (tag(d, "wOFF")) return HISN_T_WOFF;
    if (tag(d, "wOF2")) return HISN_T_WOFF2;
    if (tag(d, "icns")) return HISN_T_ICNS;
    if (!memcmp(d, "#?RA", 4) || !memcmp(d, "#?RG", 4)) return HISN_T_HDR;
    if (d[0] == 0xFF && d[1] == 0x0A) return HISN_T_JXL;
    if (n >= 12 && !memcmp(d, "\0\0\0\x0C", 4)) {
        if (tag(d + 4, "jP  ")) return HISN_T_JP2;
        if (tag(d + 4, "JXL ")) return HISN_T_JXL;
    }
    if (n >= 12 && tag(d + 4, "ftyp")) {
        static const char brands[][5] = {"heic", "heix", "heim", "heis", "hevc", "hevx",
                                         "hevm", "hevs", "mif1", "mif2", "msf1", "avif",
                                         "avis", "avci", "avcs", "miaf", "MiHE"};
        size_t end = be32(d);
        if (end > n) end = n;
        if (end > 256) end = 256;
        for (size_t o = 8; o == 8 || o + 4 <= end; o += o == 8 ? 8 : 4)
            for (size_t i = 0; i < sizeof brands / sizeof *brands; i++)
                if (tag(d + o, brands[i])) return HISN_T_HEIF;
        return HISN_T_UNKNOWN;
    }
    if (n >= 48 && tag(d + 44, "PVR!")) return HISN_T_PVR;
    if (!memcmp(d, "\0\0\1\0", 4) || !memcmp(d, "\0\0\2\0", 4)) return HISN_T_ICO;
    if (d[0] == 'B' && d[1] == 'M') return HISN_T_BMP;
    return HISN_T_UNKNOWN;
}

// ---------------------------------------------------------------- VP8L (WebP lossless)
// Reads every prefix code exactly like libwebp's ReadHuffmanCodes() and applies the size
// check introduced by libwebp 902bc919 up front. Pixels are never stored: a parse only
// needs symbol lengths, and the number of code groups is 1 + the largest meta-prefix
// *literal* (back-references and colour-cache hits can only repeat earlier values).
enum { ST_GO = 0, ST_STOP, ST_BAD, ST_LIMIT };  // STOP = truncated or refused by libwebp itself
#define MAX_CODE_LEN 15
#define FAST_BITS 9
#define GREEN_BASE (256 + 24)
#define MAX_GREEN (GREEN_BASE + (1 << 11))
// Work units for a whole file, animation frames included; one unit is about 2.5 ns on an
// M-series core and each step below is charged by its measured cost. Encoders stay far
// below this. Running out rejects the file: a limit must never become a way through.
#define VP8L_BUDGET (24 << 20)

typedef struct { const uint8_t *p; uint64_t bits, pos; size_t n; int64_t *budget; } br_t;

static uint64_t br_peek(const br_t *b) {  // >= 57 valid bits, zeros past the end
    size_t at = (size_t)(b->pos >> 3);
    uint64_t v = 0;
    if (at < b->n) {
        size_t left = b->n - at;
#if defined(__BYTE_ORDER__) && __BYTE_ORDER__ == __ORDER_LITTLE_ENDIAN__
        if (left >= 8) memcpy(&v, b->p + at, 8);
        else
#endif
            for (size_t i = 0; i < left && i < 8; i++) v |= (uint64_t)b->p[at + i] << (8 * i);
    }
    return v >> (b->pos & 7);
}
static uint32_t br_get(br_t *b, unsigned n) {
    uint32_t v = (uint32_t)(br_peek(b) & ((1u << n) - 1));
    b->pos += n;
    return v;
}
static bool br_over(const br_t *b) { return b->pos > b->bits; }
static bool spend(br_t *b, uint32_t n) { return (*b->budget -= n) >= 0; }

// Kraft equality, or exactly one used symbol. Same acceptance set as libwebp.
static bool counts_ok(const uint32_t c[MAX_CODE_LEN + 1]) {
    int64_t left = 1;
    uint32_t used = 0;
    for (int l = 1; l <= MAX_CODE_LEN; l++) used += c[l];
    if (used == 1) return true;
    for (int l = 1; l <= MAX_CODE_LEN; l++) {
        left = left * 2 - (int64_t)c[l];
        if (left < 0) return false;
    }
    return left == 0;
}

typedef struct {
    uint16_t fast[1 << FAST_BITS];  // symbol << 4 | length, or SLOW for a longer code
    uint16_t count[MAX_CODE_LEN + 1];
    uint16_t *sorted;
} code_t;
#define SLOW 0xFFFFu
#define FAST(h, v) ((h).fast[(v) & ((1u << FAST_BITS) - 1)])

static unsigned rev_bits(unsigned v, unsigned n) {
    unsigned r = 0;
    while (n--) { r = r << 1 | (v & 1); v >>= 1; }
    return r;
}

// Only called with a set that passed counts_ok().
static void build(code_t *h, const uint8_t *len, unsigned n, const uint32_t c[MAX_CODE_LEN + 1]) {
    uint32_t next[MAX_CODE_LEN + 2] = {0}, offs[MAX_CODE_LEN + 2] = {0}, used = 0;
    memset(h->fast, 0xFF, sizeof h->fast);
    h->count[0] = 0;
    for (int l = 1; l <= MAX_CODE_LEN; l++) {
        h->count[l] = (uint16_t)c[l];
        offs[l + 1] = offs[l] + c[l];
        next[l + 1] = (next[l] + c[l]) << 1;
        used += c[l];
    }
    for (unsigned s = 0; s < n; s++) {
        unsigned l = len[s];
        if (!l) continue;
        h->sorted[offs[l]++] = (uint16_t)s;
        unsigned code = next[l]++;
        if (used == 1) l = code = 0;  // a lone symbol takes no bits
        if (l <= FAST_BITS)
            for (unsigned k = rev_bits(code, l); k < 1u << FAST_BITS; k += 1u << l)
                h->fast[k] = (uint16_t)(s << 4 | l);
    }
}

static unsigned sym(br_t *b, const code_t *h) {
    uint64_t v = br_peek(b);
    unsigned f = FAST(*h, v);
    if (f != SLOW) { b->pos += f & 15; return f >> 4; }
    int32_t code = 0, first = 0, index = 0;
    *b->budget -= 8;
    for (unsigned l = 1; l <= MAX_CODE_LEN; l++, v >>= 1) {
        code |= (int32_t)(v & 1);
        int32_t c = h->count[l];
        if (code - c < first) { b->pos += l; return h->sorted[index + (code - first)]; }
        index += c;
        first = (first + c) << 1;
        code <<= 1;
    }
    b->pos += MAX_CODE_LEN;  // unreachable for a complete code
    return 0;
}

// Reads one prefix code. With out == NULL only the length histogram is kept.
static int read_code(br_t *b, unsigned alphabet, code_t *out) {
    static const uint8_t order[19] = {17, 18, 0, 1, 2, 3, 4, 5, 16, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15};
    uint8_t len[MAX_GREEN];
    uint32_t c[MAX_CODE_LEN + 1] = {0};
    if (!spend(b, 8)) return ST_LIMIT;
    if (out) memset(len, 0, alphabet);
    if (br_get(b, 1)) {  // simple code: one or two symbols of length 1
        bool two = br_get(b, 1);
        unsigned s0 = br_get(b, br_get(b, 1) ? 8 : 1), s1 = two ? br_get(b, 8) : s0;
        if (s0 < alphabet) { c[1]++; if (out) len[s0] = 1; }
        if (s1 != s0 && s1 < alphabet) { c[1]++; if (out) len[s1] = 1; }
    } else {
        uint32_t cc[MAX_CODE_LEN + 1] = {0};
        uint8_t cl[19] = {0}, lut[128] = {0};
        unsigned ncl = br_get(b, 4) + 4, only = 0, used = 0;
        for (unsigned i = 0; i < ncl; i++) {
            unsigned l = br_get(b, 3);
            cl[order[i]] = (uint8_t)l;
            if (l) { cc[l]++; used++; only = order[i]; }
        }
        if (br_over(b)) return ST_STOP;
        if (!counts_ok(cc)) return ST_BAD;
        if (!spend(b, 64)) return ST_LIMIT;
        if (used > 1) {
            unsigned code = 0;
            for (unsigned l = 1; l <= 7; l++, code <<= 1)
                for (unsigned s = 0; s < 19; s++)
                    if (cl[s] == l) {
                        for (unsigned k = rev_bits(code, l); k < 128; k += 1u << l)
                            lut[k] = (uint8_t)(l << 5 | s);
                        code++;
                    }
        }
        unsigned left = alphabet;
        if (br_get(b, 1)) {
            unsigned nb = 2 + 2 * br_get(b, 3);
            left = 2 + br_get(b, nb);
            if (br_over(b) || left > alphabet) return ST_STOP;
        }
        unsigned prev = 8;
        for (unsigned s = 0; s < alphabet && left; left--) {
            unsigned v = only, rep = 1;
            if (used > 1) {
                unsigned e = lut[br_peek(b) & 127];
                b->pos += e >> 5;
                v = e & 31;
                if (!spend(b, 2)) return ST_LIMIT;
            } else if (v < 16) {  // zero-bit code: the rest is identical
                rep = left < alphabet - s ? left : alphabet - s;
                left = 1;
            }
            bool literal = v < 16;
            if (literal) { if (v) prev = v; }
            else {
                rep = v == 16 ? 3 + br_get(b, 2) : v == 17 ? 3 + br_get(b, 3) : 11 + br_get(b, 7);
                v = v == 16 ? prev : 0;
                if (rep > alphabet - s) return ST_STOP;  // libwebp refuses this itself
            }
            c[v] += rep;
            if (out) memset(len + s, (int)v, rep);
            s += rep;
            // libwebp sees the end only when it refills before the next length, so it still builds a table when the last one is cut
            if (br_over(b)) return literal && (s == alphabet || left == 1) ? ST_BAD : ST_STOP;
        }
    }
    if (br_over(b)) return ST_STOP;
    if (!counts_ok(c)) return ST_BAD;
    if (out) {
        if (!spend(b, 128 + alphabet / 2)) return ST_LIMIT;
        build(out, len, alphabet, c);
    }
    return ST_GO;
}

static uint32_t copy_value(br_t *b, unsigned s) {
    if (s < 4) return s + 1;
    unsigned extra = (s - 2) >> 1;
    return ((2 + (s & 1)) << extra) + br_get(b, extra) + 1;
}

static int read_cache_bits(br_t *b, unsigned *green) {
    unsigned bits = 0;
    if (br_get(b, 1)) {
        bits = br_get(b, 4);
        if (bits < 1 || bits > 11) return ST_STOP;
    }
    *green = GREEN_BASE + (bits ? 1u << bits : 0);
    return br_over(b) ? ST_STOP : ST_GO;
}

// Entropy-coded sub-image (transform data, palette or meta-prefix image): always one group.
static int sub_image(br_t *b, uint32_t w, uint32_t h, uint32_t *max_group) {
    code_t code[5];
    uint16_t pool[MAX_GREEN + 3 * 256 + 40], *at = pool;
    unsigned green;
    int st = read_cache_bits(b, &green);
    if (st) return st;
    const unsigned size[5] = {green, 256, 256, 256, 40};
    for (int i = 0; i < 5; i++) {
        code[i].sorted = at;
        at += size[i];
        if ((st = read_code(b, size[i], &code[i]))) return st;
    }
    uint64_t px = 0, total = (uint64_t)w * h;
    while (px < total) {
        uint64_t before = b->pos;
        if (!spend(b, 4)) return ST_LIMIT;
        uint64_t v = br_peek(b);  // four short codes always fit in one peek
        unsigned g = FAST(code[0], v), r = SLOW, u = SLOW, a = SLOW;
        if (g < 256 << 4) {
            r = FAST(code[1], v >>= g & 15);
            u = FAST(code[2], v >>= r & 15);
            a = FAST(code[3], v >>= u & 15);
        }
        if (r != SLOW && u != SLOW && a != SLOW) {
            b->pos += (g & 15) + (r & 15) + (u & 15) + (a & 15);
            g >>= 4;
            r >>= 4;
        } else if ((g = sym(b, &code[0])) < 256) {
            r = sym(b, &code[1]);
            sym(b, &code[2]);
            sym(b, &code[3]);
        }
        if (g < 256) {
            if (br_over(b)) return ST_STOP;
            if (max_group && (r << 8 | g) > *max_group) *max_group = r << 8 | g;
            px++;
        } else if (g < GREEN_BASE) {
            uint32_t n = copy_value(b, g - 256);
            copy_value(b, sym(b, &code[4]));
            if (br_over(b) || n > total - px) return ST_STOP;
            px += n;
        } else {
            px++;
        }
        if (br_over(b)) return ST_STOP;
        if (b->pos == before) break;  // zero-bit token: every remaining one is the same
    }
    return ST_GO;
}

static uint32_t sub_size(uint32_t v, unsigned bits) { return (v + (1u << bits) - 1) >> bits; }

static int vp8l_stream(br_t *b, uint32_t w, uint32_t h) {
    unsigned seen = 0, green;
    int st;
    while (br_get(b, 1)) {
        unsigned type = br_get(b, 2);
        if (br_over(b) || (seen & 1u << type)) return ST_STOP;
        seen |= 1u << type;
        if (type <= 1) {
            unsigned bits = br_get(b, 3) + 2;
            if ((st = sub_image(b, sub_size(w, bits), sub_size(h, bits), NULL))) return st;
        } else if (type == 3) {
            unsigned colors = br_get(b, 8) + 1;
            if ((st = sub_image(b, colors, 1, NULL))) return st;
            w = sub_size(w, colors > 16 ? 0 : colors > 4 ? 1 : colors > 2 ? 2 : 3);
        }
    }
    if ((st = read_cache_bits(b, &green))) return st;
    uint32_t max_group = 0;
    if (br_get(b, 1)) {
        unsigned bits = br_get(b, 3) + 2;
        if ((st = sub_image(b, sub_size(w, bits), sub_size(h, bits), &max_group))) return st;
    }
    const unsigned size[5] = {green, 256, 256, 256, 40};
    for (uint32_t g = 0; g <= max_group; g++)
        for (int i = 0; i < 5; i++)
            if ((st = read_code(b, size[i], NULL))) return st;
    return ST_GO;
}

static int vp8l_check(const uint8_t *p, size_t n, int64_t *budget) {
    if (n < 5 || p[0] != 0x2F) return ST_GO;
    uint32_t v = le32(p + 1);
    if (v >> 29) return ST_GO;  // unknown version: the decoder refuses it
    br_t b = {p + 5, (uint64_t)(n - 5) * 8, 0, n - 5, budget};
    return vp8l_stream(&b, (v & 0x3FFF) + 1, (v >> 14 & 0x3FFF) + 1);
}

static int alph_check(const uint8_t *p, size_t n, uint32_t w, uint32_t h, int64_t *budget) {
    if (n < 2 || (p[0] & 3) != 1 || !w || !h) return ST_GO;
    br_t b = {p + 1, (uint64_t)(n - 1) * 8, 0, n - 1, budget};
    return vp8l_stream(&b, w, h);
}

// Walks RIFF chunks. (w, h) is the canvas or frame size, used for ALPH until a VP8 header
// gives the exact one.
static int webp_chunks(const uint8_t *d, size_t n, uint32_t w, uint32_t h, bool top, int64_t *budget) {
    const uint8_t *alph = NULL;
    size_t alph_n = 0, o = 0;
    int st;
    while (n - o >= 8) {
        const uint8_t *body = d + o + 8;
        size_t room = n - o - 8, len = le32(d + o + 4), have = len < room ? len : room;
        if (--*budget < 0) return ST_LIMIT;
        if (top && tag(d + o, "VP8X") && have >= 10) {
            w = le24(body + 4) + 1;
            h = le24(body + 7) + 1;
        } else if (tag(d + o, "VP8L")) {
            // libwebp hands the rest of the file, not just the chunk, to the still decoder
            if ((st = vp8l_check(body, top ? room : have, budget)) >= ST_BAD) return st;
        } else if (tag(d + o, "ALPH")) {
            if (alph && (st = alph_check(alph, alph_n, w, h, budget)) >= ST_BAD) return st;
            alph = body;
            alph_n = have;
        } else if (tag(d + o, "VP8 ") && alph) {
            uint32_t aw = w, ah = h;
            if (have >= 10 && !memcmp(body + 3, "\x9D\x01\x2A", 3)) {
                aw = (body[6] | (uint32_t)body[7] << 8) & 0x3FFF;
                ah = (body[8] | (uint32_t)body[9] << 8) & 0x3FFF;
            }
            if ((st = alph_check(alph, alph_n, aw, ah, budget)) >= ST_BAD) return st;
            alph = NULL;
        } else if (top && tag(d + o, "ANMF") && have >= 16) {
            st = webp_chunks(body + 16, have - 16, le24(body + 6) + 1, le24(body + 9) + 1, false, budget);
            if (st >= ST_BAD) return st;
        }
        if (len >= room) break;
        o += 8 + len + (len & 1);
        if (o > n) break;
    }
    return alph ? alph_check(alph, alph_n, w, h, budget) : ST_GO;
}

// ---------------------------------------------------------------- TIFF / DNG
// One budget covers every loop: entries, SubIFD values, hash probes, tiles, JPEG segments and
// padding. A unit is at most one cache miss, so the worst case stays well under 100 ms.
#define TIFF_BUDGET (512 << 10)
#define MAX_IFDS 1024  // reachable from one page through SubIFDs; the page chain is unlimited
#define SLOT_BITS 11   // open-addressing index over the queue, at most half full

typedef struct {
    buf_t b;
    bool big, full;
    int64_t budget;
    unsigned count;
    uint64_t queue[MAX_IFDS];
    uint16_t slot[1 << SLOT_BITS];
} tiff_t;
typedef struct { unsigned id, type, width; uint64_t count, values; } entry_t;

static uint16_t *find_slot(tiff_t *t, uint64_t off) {
    unsigned h = (unsigned)(off * 0x9E3779B97F4A7C15ull >> (64 - SLOT_BITS));
    for (; t->slot[h] && t->queue[t->slot[h] - 1] != off; t->budget--) h = (h + 1) & ((1u << SLOT_BITS) - 1);
    return &t->slot[h];
}
static void push_ifd(tiff_t *t, uint64_t off) {
    if (!off || off >= t->b.n) return;
    if (t->count) {
        if (t->count == 1) {  // most pages have no SubIFD: index only when needed
            memset(t->slot, 0, sizeof t->slot);
            *find_slot(t, t->queue[0]) = 1;
        }
        uint16_t *s = find_slot(t, off);
        if (*s) return;
        if (t->count == MAX_IFDS) { t->full = true; return; }
        *s = (uint16_t)(t->count + 1);
    }
    t->queue[t->count++] = off;
}

static bool read_entry(const tiff_t *t, uint64_t off, entry_t *e) {
    static const uint8_t widths[19] = {0, 1, 0, 2, 4, 0, 1, 1, 2, 4, 0, 0, 0, 4, 0, 0, 8, 8, 8};
    uint64_t id, type, inl = t->big ? 8 : 4;
    if (!rd(&t->b, off, 2, &id) || !rd(&t->b, off + 2, 2, &type) ||
        !rd(&t->b, off + 4, (unsigned)inl, &e->count)) return false;
    e->id = (unsigned)id;
    e->type = (unsigned)type;
    e->width = type < sizeof widths ? widths[type] : 0;
    e->values = off + 4 + inl;
    if (e->width && e->count > inl / e->width) return rd(&t->b, e->values, (unsigned)inl, &e->values);
    return true;
}
static bool value(const tiff_t *t, const entry_t *e, uint64_t i, uint64_t *v) {
    return e->width && i < e->count && e->values <= t->b.n && rd(&t->b, e->values + i * e->width, e->width, v);
}

// Component count of a lossless (SOF3) JPEG stream; -1 when it is not one or is truncated.
// Like common decoders, tolerates fill bytes and garbage between segments.
static int sof3_components(tiff_t *t, uint64_t at) {
    const uint8_t *p = t->b.p + at;
    size_t n = t->b.n - (size_t)at, o = 2;
    int comps = -1;
    if (n < 4 || p[0] != 0xFF || p[1] != 0xD8) return -1;
    while (--t->budget >= 0) {
        if (o >= n) return comps;
        if (p[o] != 0xFF) {
            const uint8_t *q = memchr(p + o, 0xFF, n - o);
            if (!q) { t->budget -= (int64_t)((n - o) >> 6); return comps; }
            t->budget -= (q - (p + o)) >> 6;
            o = (size_t)(q - p);
            continue;
        }
        if (n - o < 4) return comps;
        unsigned m = p[o + 1];
        if (m == 0xFF) { o++; continue; }
        if (m <= 0x01 || (m >= 0xD0 && m <= 0xD8)) { o += 2; continue; }
        if (m == 0xC3 && n - o >= 10 && (comps < 0 || p[o + 9] < comps)) comps = p[o + 9];  // the last SOF wins in the decoder
        else if (m == 0xDA || m == 0xD9 || (m >= 0xC0 && m <= 0xCF && m != 0xC4 && m != 0xC8 && m != 0xCC)) return comps;
        size_t len = be16(p + o + 2);
        o += 2 + (len < 2 ? 2 : len);
    }
    return comps;
}

// One page: an IFD of the main chain plus everything reachable through its SubIFDs.
static hisn_verdict tiff_page(tiff_t *t, uint64_t ifd, uint64_t *next) {
    const uint64_t esz = t->big ? 20 : 12;
    uint64_t v;
    entry_t e;
    *next = 0;
    t->count = 0;
    push_ifd(t, ifd);
    for (unsigned q = 0; q < t->count; q++) {
        uint64_t base = t->queue[q], entries, spp = 1;
        bool jpeg = false;
        if (--t->budget < 0) return HISN_REJECT_LIMITS;
        if (!rd(&t->b, base, t->big ? 8 : 2, &entries)) continue;
        base += t->big ? 8 : 2;
        for (uint64_t i = 0; i < entries && read_entry(t, base + i * esz, &e); i++) {
            if (--t->budget < 0) return HISN_REJECT_LIMITS;
            if (e.id == 259 && value(t, &e, 0, &v)) jpeg |= v == 7;
            else if (e.id == 277 && value(t, &e, 0, &v)) { if (v > spp) spp = v; }
            else if (e.id == 330)
                for (uint64_t k = 0; value(t, &e, k, &v); k++) {
                    push_ifd(t, v);
                    if (--t->budget < 0 || t->full) return HISN_REJECT_LIMITS;
                }
        }
        if (entries <= t->b.n / esz && rd(&t->b, base + entries * esz, t->big ? 8 : 4, &v)) {
            if (q) push_ifd(t, v);
            else *next = v;
            if (t->full) return HISN_REJECT_LIMITS;
        }
        if (!jpeg || spp < 2) continue;  // RawCamera ignores PlanarConfiguration, so it cannot excuse a mismatch
        for (uint64_t i = 0; i < entries && read_entry(t, base + i * esz, &e); i++) {
            if (--t->budget < 0) return HISN_REJECT_LIMITS;
            if (e.id != 273 && e.id != 324) continue;
            for (uint64_t k = 0; value(t, &e, k, &v); k++) {
                int comps = v < t->b.n ? sof3_components(t, v) : -1;
                if (comps >= 0 && spp > (unsigned)comps) return HISN_REJECT_DNG_COMPONENTS;
                if (--t->budget < 0) return HISN_REJECT_LIMITS;
            }
        }
    }
    return HISN_OK;
}

static hisn_verdict tiff_check(const uint8_t *d, size_t n) {
    tiff_t t;
    uint64_t ifd, next, mark, step = 0, power = 1;
    t.b = (buf_t){d, n, d[0] == 'M'};
    t.big = (t.b.be ? d[3] : d[2]) == 43;
    t.full = false;
    t.budget = TIFF_BUDGET;
    if (!rd(&t.b, t.big ? 8 : 4, t.big ? 8 : 4, &ifd)) return HISN_OK;
    for (mark = ifd; ifd && ifd < n; ifd = next) {
        hisn_verdict r = tiff_page(&t, ifd, &next);
        if (r) return r;
        if (next == mark || next == ifd) break;  // Brent: a looping chain was fully visited
        if (++step == power) { mark = next; power *= 2; step = 0; }
    }
    return HISN_OK;
}

hisn_verdict hisn_verify_image(const uint8_t *d, size_t n) {
    switch (hisn_sniff(d, n)) {
        case HISN_T_WEBP: {
            int64_t budget = VP8L_BUDGET;
            int st = webp_chunks(d + 12, n - 12, 0, 0, true, &budget);
            return st == ST_BAD ? HISN_REJECT_WEBP_HUFFMAN : st == ST_LIMIT ? HISN_REJECT_LIMITS : HISN_OK;
        }
        case HISN_T_TIFF_DNG: return tiff_check(d, n);
        default: return HISN_OK;
    }
}

// ---------------------------------------------------------------- TrueType
#define TT_BUDGET (256 << 20)  // instruction bytes + glyphs visited per file; running out rejects

static bool program_bad(const uint8_t *p, size_t n, int64_t *budget) {
    if ((*budget -= (int64_t)n) < 0) return false;
    for (size_t i = 0; i < n;) {
        unsigned op = p[i++];
        if (op == 0x8F || op == 0x90) return true;
        if (op == 0x40 || op == 0x41) {  // NPUSHB / NPUSHW
            if (i >= n) break;
            unsigned c = p[i++];
            i += op == 0x41 ? 2 * c : c;
        } else if (op >= 0xB0 && op <= 0xB7) i += op - 0xB0 + 1;  // PUSHB
        else if (op >= 0xB8 && op <= 0xBF) i += 2 * (op - 0xB8 + 1);  // PUSHW
    }
    return false;
}

static bool glyph_bad(const uint8_t *p, size_t n, int64_t *budget) {
    if (n < 10) return false;
    unsigned contours = be16(p);
    size_t o = 10;
    if (contours < 0x8000) {
        o += 2 * (size_t)contours;
    } else {
        unsigned flags;
        do {
            if (!in_range(n, o, 4)) return false;
            flags = be16(p + o);
            o += 4 + (flags & 1 ? 4 : 2) + (flags & 8 ? 2 : flags & 0x40 ? 4 : flags & 0x80 ? 8 : 0);
        } while (flags & 0x20);
        if (!(flags & 0x100)) return false;
    }
    if (!in_range(n, o, 2)) return false;
    size_t len = be16(p + o);
    o += 2;
    return program_bad(p + o, len < n - o ? len : n - o, budget);
}

typedef struct { size_t off, len; } span_t;
typedef struct { span_t glyf, loca; size_t glyphs; bool wide; } outline_t;

static bool sfnt_bad(const uint8_t *d, size_t n, size_t at, outline_t *last, int64_t *budget) {
    enum { FPGM, PREP, GLYF, LOCA, HEAD, MAXP, NT };
    static const char names[NT][5] = {"fpgm", "prep", "glyf", "loca", "head", "maxp"};
    span_t t[NT] = {{0, 0}};
    if (!in_range(n, at, 12)) return false;
    unsigned tables = be16(d + at + 4);
    for (unsigned i = 0; i < tables && in_range(n, at + 12 + 16 * (size_t)i, 16) && --*budget >= 0; i++) {
        const uint8_t *r = d + at + 12 + 16 * (size_t)i;
        size_t off = be32(r + 8), len = be32(r + 12);
        if (off >= n) continue;
        if (len > n - off) len = n - off;
        for (int k = 0; k < NT; k++)
            if (tag(r, names[k])) {
                if (k <= PREP && program_bad(d + off, len, budget)) return true;
                t[k] = (span_t){off, len};
            }
    }
    if (t[HEAD].len < 52 || t[MAXP].len < 6 || !t[GLYF].len) return false;
    const uint8_t *loca = d + t[LOCA].off, *glyf = d + t[GLYF].off;
    bool wide = be16(d + t[HEAD].off + 50) != 0;
    size_t glyphs = be16(d + t[MAXP].off + 4), max = t[LOCA].len / (wide ? 4 : 2);
    if (max < 2) return false;
    if (glyphs > max - 1) glyphs = max - 1;
    if (last->glyf.off == t[GLYF].off && last->glyf.len == t[GLYF].len && last->loca.off == t[LOCA].off &&
        last->loca.len == t[LOCA].len && last->glyphs == glyphs && last->wide == wide) return false;  // TTC sharing
    *last = (outline_t){t[GLYF], t[LOCA], glyphs, wide};
    for (size_t g = 0; g < glyphs && --*budget >= 0; g++) {
        size_t a = wide ? be32(loca + 4 * g) : 2 * (size_t)be16(loca + 2 * g);
        size_t z = wide ? be32(loca + 4 * g + 4) : 2 * (size_t)be16(loca + 2 * g + 2);
        if (z > t[GLYF].len) z = t[GLYF].len;
        if (a < z && glyph_bad(glyf + a, z - a, budget)) return true;
    }
    return false;
}

hisn_verdict hisn_verify_font(const uint8_t *d, size_t n) {
    int64_t budget = TT_BUDGET;
    outline_t last = {{0, 0}, {0, 0}, 0, false};
    bool bad = false;
    switch (hisn_sniff(d, n)) {
        case HISN_T_TTF:
        case HISN_T_OTF: bad = sfnt_bad(d, n, 0, &last, &budget); break;
        case HISN_T_TTC:
            for (size_t i = 0; n >= 12 && i < be32(d + 8) && in_range(n, 12 + 4 * i, 4) && !bad && --budget >= 0; i++)
                bad = sfnt_bad(d, n, be32(d + 12 + 4 * i), &last, &budget);
            break;
        default: return HISN_OK;
    }
    return bad ? HISN_REJECT_TTF_ADJUST : budget < 0 ? HISN_REJECT_LIMITS : HISN_OK;
}

const char *hisn_verdict_name(hisn_verdict v) {
    switch (v) {
        case HISN_OK: return "ok";
        case HISN_REJECT_WEBP_HUFFMAN: return "webp-huffman";
        case HISN_REJECT_DNG_COMPONENTS: return "dng-components";
        case HISN_REJECT_TTF_ADJUST: return "ttf-adjust";
        case HISN_REJECT_TYPE: return "type";
        case HISN_REJECT_LIMITS: return "limits";
    }
    return "invalid";
}
