// CVE-2026-114015: does this iOS silently replace a server certificate it cannot read? Calls the library function
// directly with harmless data; no network. Usage: tls cert.der [HisnFix.dylib]
#import <Foundation/Foundation.h>
#import <Security/Security.h>
#import <dlfcn.h>
#import <objc/runtime.h>

#define SYM(ret, name, ...) ret (*name)(__VA_ARGS__) = (ret (*)(__VA_ARGS__))dlsym(h, #name)

int main(int c, char **v) { @autoreleasepool {
    if (c < 2) return 2;
    if (c > 2 && !dlopen(v[2], RTLD_NOW)) { printf("%s\n", dlerror()); return 2; }
    void *h = dlopen("/usr/lib/libboringssl.dylib", RTLD_NOW);
    SYM(CFArrayRef, boringssl_helper_copy_certificates_from_CRYPTO_BUFFERs, void *, void *);
    SYM(void *, sk_new_null, void); SYM(size_t, sk_push, void *, void *); SYM(void *, CRYPTO_BUFFER_new, const void *, size_t, void *);
    id (*make)(Class, size_t) = (id (*)(Class, size_t))dlsym(RTLD_DEFAULT, "class_createInstance");
    if (!boringssl_helper_copy_certificates_from_CRYPTO_BUFFERs || !sk_new_null || !sk_push || !CRYPTO_BUFFER_new || !make) { puts("function not found"); return 2; }
    NSData *good = [NSData dataWithContentsOfFile:@(v[1])], *junk = [@"this is not a certificate" dataUsingEncoding:NSUTF8StringEncoding];
    if (!good) return 2;
    NSArray *sets = @[@[good], @[good, good], @[junk, good], @[good, junk], @[junk]], *names = @[@"good", @"good,good", @"junk,good", @"good,junk", @"junk"];
    int bad = 0;
    for (NSUInteger i = 0; i < sets.count; i++) {
        void *list = sk_new_null();
        for (NSData *d in sets[i]) sk_push(list, CRYPTO_BUFFER_new(d.bytes, d.length, NULL));
        void *ctx = (void *)CFBridgingRetain(make(NSObject.class, 8192)); // the real context is an object; only empty fields are read
        CFArrayRef r = boringssl_helper_copy_certificates_from_CRYPTO_BUFFERs(ctx, list);
        BOOL kept = r && CFArrayGetCount(r) && [CFBridgingRelease(SecCertificateCopyData((SecCertificateRef)CFArrayGetValueAtIndex(r, 0))) isEqual:sets[i][0]];
        BOOL ok = [sets[i][0] isEqual:good] ? kept : !r;
        bad += !ok;
        printf("%-10s %s%s\n", [names[i] UTF8String], !r ? "refused" : kept ? "accepted" : "accepted, FIRST CERTIFICATE REPLACED", ok ? "" : "  <- wrong");
    }
    puts(bad ? "VULNERABLE" : "ok");
    return bad != 0;
} }
