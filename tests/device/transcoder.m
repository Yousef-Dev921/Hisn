// Asks IMTranscoderAgent for previews of local files; see README.md.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <objc/message.h>
#import <dlfcn.h>

typedef struct { double maxPxWidth; CGSize min; double scale; BOOL sticker; BOOL up; } Constraints;

int main(int argc, char **argv) {
    @autoreleasepool {
        __block int left = argc - 1;
        dlopen("/System/Library/PrivateFrameworks/IMTranscoding.framework/IMTranscoding", RTLD_NOW);
        id controller = ((id (*)(id, SEL))objc_msgSend)(NSClassFromString(@"IMTranscodeController"), sel_registerName("sharedInstance"));
        for (int i = 1; i < argc; i++) {
            NSURL *source = [NSURL fileURLWithPath:@(argv[i])];
            NSURL *preview = [NSURL fileURLWithPath:[NSString stringWithFormat:@"/var/mobile/tmp-hisn-prev-%d.png", i]];
            Constraints constraints = {600, {100, 100}, 3, NO, NO};
            id done = ^(NSURL *url, CGSize size, id error) {
                printf("%-60s %s %.0fx%.0f\n", argv[i], size.width > 0 ? "preview" : "refused", size.width, size.height);
                left--;
                if (!left) CFRunLoopStop(CFRunLoopGetMain());
            };
            ((void (*)(id, SEL, id, id, Constraints, id))objc_msgSend)(controller, sel_registerName("generatePreview:previewURL:constraints:completionBlock:"), source, preview, constraints, done);
        }
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, 8, false);
        printf("unanswered: %d\n", left);
        for (int i = 1; i < argc; i++)
            [NSFileManager.defaultManager removeItemAtPath:[NSString stringWithFormat:@"/var/mobile/tmp-hisn-prev-%d.png", i] error:nil];
    }
}
