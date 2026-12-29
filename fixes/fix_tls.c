// CVE-2026-114015: a server certificate that cannot be read is silently replaced by the next one.
//
// iOS turns the certificates that a TLS server sent into objects one by one and skips any it cannot read. If the
// server's own certificate, the first one, is skipped, the next one takes its place and is checked instead, so the
// check says nothing about the server that is really connected. This was reproduced on iOS 16.5 (tests/device/tls.m).
//
// The function that builds the list is public in libboringssl. After it has run, the first object must still be the
// certificate that was sent first; otherwise the list is dropped, which callers treat as a failed connection. An
// unreadable extra certificate later in the list is harmless and stays allowed, so misconfigured servers keep working.
// Calif's firmware comparison shows that Apple's fix in iOS 27.3.1 is in the same function and also makes an unreadable
// first certificate fatal. The function serves both sides of a connection, so this also covers AirDrop, where the
// receiver checks the sender's certificate.
// The cause was published by the authors of BoringSSLCertFix and cve-2026-114015-fix; this is an independent patch.
#include "fix.h"
#include <CoreFoundation/CoreFoundation.h>
#include <Security/Security.h>
#include <dlfcn.h>
#include <string.h>
#include <substrate.h>

static CFArrayRef (*orig)(void *, const void *);
static size_t (*count)(const void *);
static const void *(*item)(const void *, size_t);
static const uint8_t *(*bytes)(const void *);
static size_t (*length)(const void *);

// The list of what the server sent. iOS after 18.1 no longer offers the two functions that read it, so there it is read directly:
// BoringSSL keeps the number of entries first and the address of the entries second. A list that does not look like
// that counts as empty, and Apple's result is then passed on unchanged.
struct list { size_t count; const void *const *items; };
static size_t direct_count(const void *l) {
    const struct list *s = l;
    // The server chooses the number, so the limit must be above anything it can send, or a long list switches the check
    // off. A TLS message is under 16 MB and every certificate takes some bytes of it.
    return s->count < (1u << 24) && s->items && (uintptr_t)s->items % sizeof(void *) == 0 ? s->count : 0;
}
static const void *direct_item(const void *l, size_t i) { return ((const struct list *)l)->items[i]; }

static bool first_is_kept(CFArrayRef made, const void *sent) {
    const void *buf = item(sent, 0);
    SecCertificateRef c = CFArrayGetCount(made) ? (SecCertificateRef)CFArrayGetValueAtIndex(made, 0) : NULL;
    if (!buf || !c || CFGetTypeID(c) != SecCertificateGetTypeID()) return false;
    CFDataRef der = SecCertificateCopyData(c);
    bool same = der && (size_t)CFDataGetLength(der) == length(buf) && memcmp(CFDataGetBytePtr(der), bytes(buf), length(buf)) == 0;
    if (der) CFRelease(der);
    return same;
}

static CFArrayRef copy_certificates(void *ctx, const void *sent) {
    CFArrayRef made = orig(ctx, sent);
    if (!made || !sent || !count(sent) || first_is_kept(made, sent)) return made;
    CFRelease(made);
    hisn_fix_refused(HISN_FIX_TLS);
    return NULL;
}

static bool install(void) {
    void *h = dlopen("/usr/lib/libboringssl.dylib", RTLD_NOLOAD | RTLD_LAZY);
    if (!h) return false;
    void *f = dlsym(h, "boringssl_helper_copy_certificates_from_CRYPTO_BUFFERs");
    count = (size_t (*)(const void *))dlsym(h, "sk_num");
    item = (const void *(*)(const void *, size_t))dlsym(h, "sk_value");
    if (!count || !item) { count = direct_count; item = direct_item; }
    bytes = (const uint8_t *(*)(const void *))dlsym(h, "CRYPTO_BUFFER_data");
    length = (size_t (*)(const void *))dlsym(h, "CRYPTO_BUFFER_len");
    if (f && bytes && length) MSHookFunction(f, (void *)copy_certificates, (void **)&orig);
    return orig != NULL;
}

const hisn_fix hisn_fix_TLS = {"/usr/lib/libboringssl.dylib", NULL, install, false};
