// fixes/fix_tls.c with a stand-in for the library that reads the certificates of a server: is the list dropped exactly when
// the first certificate is not the one that was sent first?
#include "check.h"
#include <CoreFoundation/CoreFoundation.h>
#include <Security/Security.h>
#include <dlfcn.h>
#include <stdbool.h>

typedef struct { const uint8_t *data; size_t len; } buffer;
typedef struct { size_t count; const buffer *const *items; } sent_list;   // as BoringSSL keeps it
static bool library, readers, contents, maker;   // which functions this iOS offers
static size_t t_num(const void *l) { return ((const sent_list *)l)->count; }
static const void *t_value(const void *l, size_t i) { return ((const sent_list *)l)->items[i]; }
static const uint8_t *t_data(const void *b) { return ((const buffer *)b)->data; }
static size_t t_len(const void *b) { return ((const buffer *)b)->len; }
// Like iOS before the fix: a certificate that cannot be read is left out without a word.
static bool answer_nothing;
static CFArrayRef t_copy(void *ctx, const void *sent) {
    (void)ctx;
    if (answer_nothing) return NULL;
    CFMutableArrayRef a = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
    for (size_t i = 0; sent && i < t_num(sent) && i < 10; i++) {
        const buffer *b = t_value(sent, i);
        CFDataRef d = CFDataCreate(NULL, b->data, (CFIndex)b->len);
        SecCertificateRef c = SecCertificateCreateWithData(NULL, d);
        if (c) { CFArrayAppendValue(a, c); CFRelease(c); }
        CFRelease(d);
    }
    return a;
}
static void *t_dlopen(const char *path, int mode) { CHECK(!strcmp(path, "/usr/lib/libboringssl.dylib") && (mode & RTLD_NOLOAD)); return library ? &library : NULL; }
static void *t_dlsym(void *h, const char *name) {
    CHECK(h == &library);
    if (!strcmp(name, "boringssl_helper_copy_certificates_from_CRYPTO_BUFFERs")) return maker ? (void *)t_copy : NULL;
    if (!strcmp(name, "sk_num")) return readers ? (void *)t_num : NULL;
    if (!strcmp(name, "sk_value")) return readers ? (void *)t_value : NULL;
    if (!strcmp(name, "CRYPTO_BUFFER_data")) return contents ? (void *)t_data : NULL;
    if (!strcmp(name, "CRYPTO_BUFFER_len")) return contents ? (void *)t_len : NULL;
    return NULL;
}
static CFArrayRef (*copy)(void *, const void *);
void MSHookFunction(void *symbol, void *replace, void **result) { CHECK(symbol == (void *)t_copy); copy = (CFArrayRef (*)(void *, const void *))replace; *result = symbol; }
static int refusals;
#define dlopen t_dlopen
#define dlsym t_dlsym
#include "../../fixes/fix_tls.c"
void hisn_fix_refused(hisn_fix_id id) { CHECK(id == HISN_FIX_TLS); refusals++; }

// An ordinary certificate made for this test (CN=a). With another last byte of the signature it is another certificate of the same length.
static const uint8_t one[] = {
    48,130,1,75,48,129,242,160,3,2,1,2,2,20,88,220,185,86,47,248,163,236,132,195,133,38,42,91,159,231,188,91,241,59,48,10,6,8,42,134,
    72,206,61,4,3,2,48,12,49,10,48,8,6,3,85,4,3,12,1,97,48,30,23,13,50,54,49,50,50,54,48,55,52,48,53,48,90,23,13,51,
    54,49,50,50,51,48,55,52,48,53,48,90,48,12,49,10,48,8,6,3,85,4,3,12,1,97,48,89,48,19,6,7,42,134,72,206,61,2,1,6,
    8,42,134,72,206,61,3,1,7,3,66,0,4,236,74,133,22,95,62,51,198,128,160,61,25,174,208,179,178,98,167,102,237,75,255,207,69,252,4,234,
    253,159,175,231,64,32,142,84,174,5,152,125,107,214,9,217,45,106,169,171,14,0,202,15,92,228,131,241,146,121,221,173,210,118,223,165,123,163,50,48,
    48,48,29,6,3,85,29,14,4,22,4,20,155,154,7,163,49,137,188,48,23,57,138,25,153,186,58,146,114,167,127,154,48,15,6,3,85,29,19,1,
    1,255,4,5,48,3,1,1,255,48,10,6,8,42,134,72,206,61,4,3,2,3,72,0,48,69,2,33,0,163,7,66,79,182,137,208,64,118,235,76,
    249,67,116,34,221,129,73,234,234,246,105,160,55,203,230,172,164,132,78,59,240,2,32,77,196,186,130,130,44,107,215,25,146,171,121,19,79,6,113,184,
    179,181,133,190,105,243,213,229,131,187,151,201,178,216,137
};
static uint8_t two[sizeof one];
static const buffer a = {one, sizeof one}, b = {two, sizeof one}, text = {(const uint8_t *)"this is not a certificate", 25};

static CFIndex passed(const buffer *x, const buffer *y) {   // how many certificates the caller gets; -1: none, the connection fails
    const buffer *const items[] = {x, y};
    const sent_list l = {(x != NULL) + (y != NULL), items};
    CFArrayRef r = copy(NULL, &l);
    CFIndex n = r ? CFArrayGetCount(r) : -1;
    if (r) CFRelease(r);
    return n;
}

int main(void) {
    memcpy(two, one, sizeof one); two[sizeof one - 1] ^= 1;
    for (int i = 0; i < 4; i++) {   // nothing is changed when the library or one of its functions is missing
        library = i != 0; maker = i != 1; contents = i != 2; readers = i == 3; orig = NULL; copy = NULL;
        CHECK(install() == (i == 3) && !!copy == (i == 3));
    }
    // the server chooses how many it sends
    static const buffer *many[1001];
    for (int i = 0; i < 1001; i++) many[i] = &a;
    many[0] = &text;
    const sent_list longer = {1001, many};
    for (int i = 0; i < 2; i++) {   // iOS 18.4 and later do not offer sk_num and sk_value
        readers = i == 0; CHECK(install()); refusals = 0;
        CHECK(passed(&a, NULL) == 1 && passed(&a, &b) == 2 && passed(&b, &a) == 2 && passed(&a, &a) == 2);
        CHECK(passed(&a, &text) == 1);   // an unreadable extra one is harmless
        CHECK(passed(NULL, NULL) == 0 && !refusals);
        CHECK(passed(&text, &a) == -1 && refusals == 1); CHECK(passed(&text, NULL) == -1 && refusals == 2); CHECK(passed(&text, &text) == -1 && refusals == 3);
        answer_nothing = true; CHECK(passed(&a, &b) == -1 && refusals == 3); answer_nothing = false;
        CHECK(!copy(NULL, &longer) && refusals == 4);   // a long list is checked like a short one
        CFArrayRef r = copy(NULL, NULL); CHECK(r && !CFArrayGetCount(r)); if (r) CFRelease(r);
    }
    // the first one is replaced by one that only has the same length
    const buffer *const items[] = {&a};
    const sent_list l = {1, items};
    CFDataRef d = CFDataCreate(NULL, two, sizeof two), e = CFDataCreate(NULL, one, sizeof one);
    SecCertificateRef other = SecCertificateCreateWithData(NULL, d), same = SecCertificateCreateWithData(NULL, e);
    CHECK(other && same);
    CFArrayRef wrong = CFArrayCreate(NULL, (const void **)&other, 1, &kCFTypeArrayCallBacks), right = CFArrayCreate(NULL, (const void **)&same, 1, &kCFTypeArrayCallBacks);
    CHECK(!first_is_kept(wrong, &l) && first_is_kept(right, &l));
    CFRelease(wrong); CFRelease(right); CFRelease(other); CFRelease(same); CFRelease(d); CFRelease(e);
    // something else than a list is not read
    const sent_list odd[] = {{1u << 24, items}, {1, NULL}, {1, (const buffer *const *)((const char *)items + 1)}};
    for (int i = 0; i < 3; i++) CHECK(direct_count(&odd[i]) == 0);
    return finish("server certificates");
}
