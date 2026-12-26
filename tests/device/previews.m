// Which program would make iMessage's automatic preview of an attachment? See README.md.
// usage: previews [copy of HisnMedia.dylib [file...]]
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/message.h>

static void show(id manager, NSString *label, NSString *path) {
    Class c = ((Class (*)(id, SEL, id))objc_msgSend)(manager, sel_registerName("_previewGeneratorClassForSourceURL:"), [NSURL fileURLWithPath:path]);
    BOOL none = !c || [NSStringFromClass(c) isEqual:@"IMPreviewGenerator"];
    printf("%-16s %s\n", label.UTF8String, none ? "no preview" : class_getName(c));
}

int main(int argc, char **argv) {
    @autoreleasepool {
        dlopen("/System/Library/PrivateFrameworks/IMSharedUtilities.framework/IMSharedUtilities", RTLD_NOW);
        void *lib = argc > 1 ? dlopen(argv[1], RTLD_NOW) : NULL;
        const char *state = lib ? dlsym(lib, "hisn_media_state") : NULL;
        if (argc > 1) printf("%s\n", state ?: dlerror());
        id manager = [NSClassFromString(@"IMPreviewGeneratorManager") new];
        if (!manager) { puts("this iOS version works differently"); return 1; }
        for (int i = 2; i < argc; i++) show(manager, @(argv[i]).lastPathComponent, @(argv[i]));
        for (NSString *type in [@"jpg heic mov vcf pkpass watchface order zip" componentsSeparatedByString:@" "]) {
            NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:[@"hisn-preview." stringByAppendingString:type]];
            [@"no real content" writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:NULL];
            show(manager, type, path);
            [NSFileManager.defaultManager removeItemAtPath:path error:NULL];
        }
    }
    return 0;
}
