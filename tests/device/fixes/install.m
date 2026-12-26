// Does a fix find what it changes on this iOS version? This program is copied to the name of the system program a fix is
// for, loads HisnFix and then Apple's library, and makes ordinary requests. The real system programs are not touched.
// usage: imagent|profiled|ASVAssetViewer|ASVAssetThumbnail HisnFix.dylib LIBRARY
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/runtime.h>

// These two classes are inside the system programs themselves, so the test brings its own.
@interface MCProfileServicer : NSObject
@end
@implementation MCProfileServicer
- (void)setParametersForSettingsByType:(id)t configurationUUID:(id)u toSystem:(BOOL)s user:(BOOL)m passcode:(id)p credentialSet:(id)c completion:(void (^)(NSError *))done { done(nil); }
@end
__attribute__((objc_runtime_name("ASVAssetThumbnail.ThumbnailProvider"))) @interface Thumbnail : NSObject
@end
@implementation Thumbnail
- (void)provideThumbnailForFileRequest:(id)r completionHandler:(void (^)(id, NSError *))done { done(r, nil); }
@end
@interface NSObject (Known)
- (void)preparePreviewOfFileAtURL:(id)u completionHandler:(void (^)(NSError *))d;
@end

int main(int c, char **v) { @autoreleasepool {
    if (c < 3) return 2;
    void *h = dlopen(v[1], RTLD_NOW);
    const char *state = h ? dlsym(h, "hisn_fix_state") : NULL, *me = getprogname();
    if (!state || !dlopen(v[2], RTLD_NOW)) { printf("%s: %s\n", me, dlerror()); return 2; }
    usleep(400000);   // longer than HisnFix waits for the classes
    __block const char *said = "";
    if (!strcmp(me, "profiled")) {
        NSMutableArray *a = [NSMutableArray array];
        for (NSString *k in @[@"allowCamera", @"allowUSBRestrictedMode"])
            [[MCProfileServicer new] setParametersForSettingsByType:@{@"restrictedBool": @{k: @{}}} configurationUUID:nil toSystem:NO user:YES passcode:nil credentialSet:nil completion:^(NSError *e) { [a addObject:e ? @"refused" : @"allowed"]; }];
        said = [[NSString stringWithFormat:@"camera setting %@, USB setting %@ (only blocked while the device is locked)", a[0], a[1]] UTF8String];
    }
    if (!strcmp(me, "ASVAssetThumbnail")) [[Thumbnail new] provideThumbnailForFileRequest:@"file" completionHandler:^(id x, NSError *e) { said = x || !e ? "thumbnail made" : "thumbnail refused"; }];
    if (!strcmp(me, "ASVAssetViewer")) {
        id p = class_createInstance(objc_getClass("AssetViewer.PreviewViewController"), 0);
        [p preparePreviewOfFileAtURL:[NSURL fileURLWithPath:@"/none.usdz"] completionHandler:^(NSError *e) { said = e ? "preview refused" : "preview made"; }];
        (void)CFBridgingRetain(p);   // never set up, so it must not be torn down either
    }
    printf("%s: %s %s\n", me, state, said);
} }
