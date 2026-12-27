// Which crash reports may switch Hisn off: only those inside Hisn's own start-up.
#import "../HUtil.h"
#define HCrashIsOurStartup(r) (HCrashPlace(r) != nil)
static NSString *proc = @"/usr/libexec/imagent", *bundle;
static BOOL noPath;
static id launched = @"2026-12-25 04:06:28.0597 +0300", captured = @"2026-12-25 04:06:28.7740 +0300";
static NSData *rep(NSArray *frames) {
    NSArray *names = @[@"HisnWeb.dylib", @"dyld", @"WebCore", @"HisnMedia.dylib", @"libdyld.dylib", @"Other.dylib", @"app/HisnWeb.dylib", @"HisnFix.dylib"];
    NSMutableArray *img = [NSMutableArray array], *fr = [NSMutableArray array];
    for (NSString *n in names) // the app's own library with our name must not count
        [img addObject:@{@"name": [n hasPrefix:@"app/"] ? @"HisnWeb.dylib" : n, @"path": [n hasPrefix:@"app/"] ? @"/var/containers/x.app/HisnWeb.dylib" : [@"/jb/usr/lib/" stringByAppendingString:n]}];
    if (noPath) img[0] = @{@"name": @"HisnWeb.dylib"};
    for (NSArray *f in frames) [fr addObject:@{@"imageIndex": @([names indexOfObject:f[0]]), @"imageOffset": @(0x100 + fr.count), @"symbol": f[1]}];
    NSData *b = [NSJSONSerialization dataWithJSONObject:@{@"procPath": proc, @"procLaunch": launched, @"captureTime": captured, @"bundleInfo": bundle ? @{@"CFBundleIdentifier": bundle} : @{}, @"faultingThread": @0, @"threads": @[@{@"frames": fr}], @"usedImages": img} options:0 error:NULL];
    NSMutableData *d = [[@"{\"app_name\":\"x\"}\n" dataUsingEncoding:NSUTF8StringEncoding] mutableCopy]; [d appendData:b]; return d;
}
int main(void) { @autoreleasepool {
    NSArray *init = @[@"dyld", @"dyld4::Loader::runInitializersBottomUp"];
    int bad = 0;
#define T(x, want) do { if ((x) != (want)) { bad++; printf("FAIL line %d\n", __LINE__); } } while (0)
    T(HCrashIsOurStartup(rep(@[@[@"HisnWeb.dylib", @""], init])), YES);
    T(HCrashIsOurStartup(rep(@[@[@"WebCore", @"x"], @[@"HisnMedia.dylib", @""], init])), YES);
    T(HCrashIsOurStartup(rep(@[@[@"WebCore", @"decode"], @[@"HisnWeb.dylib", @"h_upd"], @[@"WebCore", @"load"]])), NO); // a page's image
    T(HCrashIsOurStartup(rep(@[@[@"WebCore", @"x"], init])), NO);                     // initializer of another library
    T(HCrashIsOurStartup(rep(@[@[@"HisnWeb.dylib", @""], @[@"libdyld.dylib", @"x"], init])), YES);
    T(HCrashIsOurStartup(rep(@[@[@"app/HisnWeb.dylib", @""], init])), NO);
    T(HCrashIsOurStartup(rep(@[@[@"HisnWeb.dylib", @"h_data"], @[@"Other.dylib", @"load"], init])), NO); // our hook, used by another tweak
    T(HCrashIsOurStartup(rep(@[init, @[@"HisnWeb.dylib", @""]])), NO);                // wrong order
    T(HCrashIsOurStartup(rep(@[@[@"HisnFix.dylib", @"image_added"], @[@"dyld", @"dyld4::RuntimeState::notifyLoad"]])), YES); // dyld calls it for every new image
    T(HCrashIsOurStartup(rep(@[@[@"HisnFix.dylib", @"copy_certificates"], @[@"Other.dylib", @"handshake"], @[@"dyld", @"start"]])), NO);
    T(HCrashIsOurStartup(rep(@[@[@"dyld", @"missing symbol"], @[@"HisnWeb.dylib", @""], @[@"dyld", @""]])), YES);
    noPath = YES; T(HCrashIsOurStartup(rep(@[@[@"HisnWeb.dylib", @""], init])), NO); noPath = NO; // must not abort either
    // Hisn starts with the web page process, so a later crash there is the page's, whatever its stack looks like
    proc = @"/System/Library/Frameworks/WebKit.framework/XPCServices/com.apple.WebKit.WebContent.xpc/com.apple.WebKit.WebContent";
    T(HCrashIsOurStartup(rep(@[@[@"HisnWeb.dylib", @""], init])), YES);
    captured = @"2026-12-25 04:06:31.0700 +0300"; T(HCrashIsOurStartup(rep(@[@[@"HisnWeb.dylib", @""], init])), NO);
    captured = @"junk"; T(HCrashIsOurStartup(rep(@[@[@"HisnWeb.dylib", @""], init])), NO);
    launched = @5; T(HCrashIsOurStartup(rep(@[@[@"HisnWeb.dylib", @""], init])), NO);
    proc = @"/usr/libexec/imagent"; T(HCrashIsOurStartup(rep(@[@[@"HisnFix.dylib", @""], init])), YES);
    // Another developer's app may crash on purpose with our names in the stack
    proc = @"/private/var/containers/Bundle/Application/U/Game.app/Game"; bundle = @"com.game"; T(HCrashIsOurStartup(rep(@[@[@"HisnFix.dylib", @""], init])), NO);
    bundle = nil; T(HCrashIsOurStartup(rep(@[@[@"HisnFix.dylib", @""], init])), NO);
    bundle = @"net.whatsapp.WhatsApp"; T(HCrashIsOurStartup(rep(@[@[@"HisnMedia.dylib", @""], init])), YES);
    T([HCrashPlace(rep(@[@[@"WebCore", @"x"], @[@"HisnMedia.dylib", @""], init])) isEqual:@"HisnMedia.dylib+0x101"], YES); // where, for the report
    T(HCrashIsOurStartup(nil), NO); T(HCrashIsOurStartup([@"{}\n[1]" dataUsingEncoding:4]), NO); T(HCrashIsOurStartup([@"no newline" dataUsingEncoding:4]), NO);
    puts(bad ? "guard tests FAILED" : "guard tests passed"); return bad != 0;
} }
NSString *HRealPath(NSString *p) { return p; } NSString *HJBRoot(void) { return @"/jb"; }
BOOL HPathInside(NSString *p, NSString *d) { return [p hasPrefix:[d stringByAppendingString:@"/"]]; }
BOOL HNeedRoot(void) { return NO; } NSData *HReadFile(NSString *p, size_t m, NSString **e) { (void)p; (void)m; (void)e; return nil; }
void HErr(NSString *f, ...) { (void)f; } void HOut(NSString *f, ...) { (void)f; } BOOL HWriteAtomic(NSString *p, NSData *d, NSString **e) { (void)p; (void)d; (void)e; return NO; } int HCmdApply(NSInteger l) { (void)l; return 0; }
NSArray<NSString *> *HMediaBundles(void) { return @[@"net.whatsapp.WhatsApp"]; }
