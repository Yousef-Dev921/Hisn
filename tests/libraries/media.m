// media/HisnMedia.c with stand-ins for iMessage's attachment service: which previews are refused, and where Hisn stays out.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include "phone.h"
#include "../../shared/hisn_imageio.h"

static hisn_policy protected;
hisn_imageio_state hisn_imageio;
static int protections;
void hisn_imageio_protect(const hisn_policy *p, bool allow_jp2) { CHECK(!allow_jp2); protections++; protected = *p; hisn_imageio.types = p->media_types; hisn_imageio.hooks = p->media_verify ? 7 : 0; }
bool hisn_imageio_bad_url(CFURLRef u) { return [((__bridge NSURL *)u).lastPathComponent hasPrefix:@"malformed"]; }

@interface IMPreviewGenerator : NSObject @end
@implementation IMPreviewGenerator @end
#define X(name) @interface name : IMPreviewGenerator @end @implementation name @end
X(IMImagePreviewGenerator) X(IMPassPreviewGenerator) X(IMWatchfacePreviewGenerator) X(IMOrderPreviewGenerator)
#undef X
@interface IMPreviewGeneratorManager : NSObject @end
@implementation IMPreviewGeneratorManager
- (Class)_previewGeneratorClassForSourceURL:(NSURL *)u {   // by the end of the name, like the real one
    NSDictionary *d = @{@"webp": IMImagePreviewGenerator.class, @"pkpass": IMPassPreviewGenerator.class, @"watchface": IMWatchfacePreviewGenerator.class, @"order": IMOrderPreviewGenerator.class};
    return d[u.pathExtension] ?: IMPreviewGenerator.class;
}
@end
static NSString *who;   // the running program
#define CFBundleGetIdentifier(b) ((__bridge CFStringRef)who)
static const char *form;   // of the method, when it is another one than on iOS 16.5
#define method_getTypeEncoding(m) (form ?: method_getTypeEncoding(m))
#include "../../media/HisnMedia.c"

static NSString *pick(NSString *file) { return NSStringFromClass([[IMPreviewGeneratorManager new] _previewGeneratorClassForSourceURL:[NSURL fileURLWithPath:file]]); }
static Method method(void) { return class_getInstanceMethod(IMPreviewGeneratorManager.class, @selector(_previewGeneratorClassForSourceURL:)); }
static IMP apple;
static void start(NSString *program, int level) {   // a new process
    method_setImplementation(method(), apple);
    who = program; protections = 0; hisn_imageio = (hisn_imageio_state){0};
    hisn_policy_defaults(&given, level);
    memset(c_rare, 0, sizeof c_rare); o_pick = NULL; c_none = nil;
    memset((char *)hisn_media_state, 0, sizeof hisn_media_state); strlcpy((char *)hisn_media_state, "HISNMED1:", sizeof hisn_media_state);
}
static const char *said(void) {   // the state text without the time at its end
    static char t[sizeof hisn_media_state];
    memcpy(t, (const char *)hisn_media_state, sizeof t);
    char *us = strstr(t, ";us=");
    if (us) *us = 0;
    return t + 9;
}
static NSString *const kService = @"com.apple.imtranscoding.IMTranscoderAgent";

int main(void) { @autoreleasepool {
    apple = method_getImplementation(method());
    start(@"com.apple.MobileSMS", 1); hisn_media_init();
    SAME(said(), "types=1;hooks=7;policy=default"); CHECK(protected.media_types && method_getImplementation(method()) == apple);
    start(@"com.apple.MobileSMS", 1); given.from_file = true; hisn_media_init(); SAME(said(), "types=1;hooks=7;policy=file");
    // the service keeps its own list of image types; Hisn decides about the previews
    start(kService, 1); hisn_media_init();
    SAME(said(), "types=2;hooks=7;msg=2;policy=default"); CHECK(protections == 1 && !protected.media_types && protected.media_verify);
    CHECK([pick(@"/a/good.webp") isEqual:@"IMImagePreviewGenerator"] && [pick(@"/a/malformed.webp") isEqual:@"IMPreviewGenerator"] && [pick(@"/a/x.zip") isEqual:@"IMPreviewGenerator"]);
    for (NSString *f in @[@"/a/x.pkpass", @"/a/x.watchface", @"/a/x.order"]) CHECK([pick(f) isEqual:@"IMPreviewGenerator"]);
    start(kService, 1); given.msg_rare = true; hisn_media_init();
    SAME(said(), "types=2;hooks=7;msg=1;policy=default"); CHECK([pick(@"/a/x.pkpass") isEqual:@"IMPassPreviewGenerator"] && [pick(@"/a/malformed.webp") isEqual:@"IMPreviewGenerator"]);
    start(kService, 1); given.media_verify = false; hisn_media_init();   // switched off: no file is checked
    CHECK([pick(@"/a/malformed.webp") isEqual:@"IMImagePreviewGenerator"] && [pick(@"/a/x.pkpass") isEqual:@"IMPreviewGenerator"]);
    // a method of another form is left alone, and the text says so
    start(kService, 1); form = "#32@0:8@16@24"; hisn_media_init(); form = NULL;
    SAME(said(), "types=2;hooks=7;msg=-1;policy=default"); CHECK(method_getImplementation(method()) == apple);
    // turned off, or left out by the user: nothing is touched
    start(kService, 1); given.enabled = false; hisn_media_init(); SAME(said(), ""); CHECK(!protections && method_getImplementation(method()) == apple);
    start(@"net.whatsapp.WhatsApp", 1); strcpy(given.exclude, ",com.a,net.whatsapp.WhatsApp,"); hisn_media_init(); SAME(said(), ""); CHECK(!protections);
    start(@"ph.telegra.Telegraph", 1); strcpy(given.exclude, ",com.a,net.whatsapp.WhatsApp,"); hisn_media_init(); CHECK(protections == 1);
    // the processes that open untrusted images; without this test, a missing one would not be noticed
    NSArray *want = @[@"com.apple.MobileSMS", @"com.apple.mobilemail", @"net.whatsapp.WhatsApp", @"ph.telegra.Telegraph", @"org.whispersystems.signal", kService];
    NSDictionary *filter = [NSDictionary dictionaryWithContentsOfFile:@"../../media/HisnMedia.plist"];
    CHECK([[NSSet setWithArray:filter[@"Filter"][@"Bundles"]] isEqual:[NSSet setWithArray:want]]);
    return finish("message apps");
} }
