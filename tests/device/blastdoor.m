// Does iMessage's preview service hand a received Wallet pass to its parser (BlastDoor) by itself?
// Nothing is parsed or sent: the call is only counted. Usage: blastdoor [copy of HisnMedia.dylib]
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/runtime.h>

static int calls;
static void count_call(id self, SEL cmd, id url, id block) { calls++; }

int main(int c, char **v) { @autoreleasepool {
    dlopen("/System/Library/PrivateFrameworks/IMSharedUtilities.framework/IMSharedUtilities", RTLD_NOW);
    if (c > 1 && !dlopen(v[1], RTLD_NOW)) { printf("%s\n", dlerror()); return 2; }
    Method ask = class_getClassMethod(NSClassFromString(@"IMAttachmentBlastdoor"), NSSelectorFromString(@"generatePassPreview:withCompletionBlock:"));
    id manager = [NSClassFromString(@"IMPreviewGeneratorManager") new];
    SEL make = NSSelectorFromString(@"generateAndPersistMetadataFromSourceURL:destinationURL:size:constraints:error:");
    NSMethodSignature *sig = [manager methodSignatureForSelector:make];
    if (!ask || !sig) { puts("this iOS version works differently"); return 2; }
    method_setImplementation(ask, (IMP)count_call);
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:@"hisn-test.pkpass"];
    [@"x" writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
    NSURL *in = [NSURL fileURLWithPath:path], *out = [NSURL fileURLWithPath:[path stringByAppendingString:@".out"]];
    CGSize size = CGSizeZero, *sizep = &size;
    char constraints[256] = {0};
    NSError *__autoreleasing error = nil;
    void *errorp = &error;
    NSInvocation *i = [NSInvocation invocationWithMethodSignature:sig];
    i.target = manager;
    i.selector = make;
    [i setArgument:&in atIndex:2]; [i setArgument:&out atIndex:3]; [i setArgument:&sizep atIndex:4]; [i setArgument:constraints atIndex:5]; [i setArgument:&errorp atIndex:6];
    dispatch_async(dispatch_get_global_queue(0, 0), ^{ [i invoke]; }); // would wait for an answer that never comes
    sleep(2);
    printf("pass: %s\n", calls ? "handed to BlastDoor" : "not handed over");
    [NSFileManager.defaultManager removeItemAtPath:path error:nil];
    fflush(stdout);
    _exit(calls != 0);
} }
