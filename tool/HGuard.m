#import "HUtil.h"
#import <sys/stat.h>
#import <unistd.h>

// Turns Hisn off by itself when Hisn breaks the process it is loaded into. launchd runs this when a crash report is
// written; nothing stays resident.
//
// A web page can crash Safari on purpose, so ordinary crashes must never count: that would let a page switch the
// protection off. Only crashes in code of Hisn that dyld calls directly do, above all its start-up, which runs before any
// page or message is opened. Pages and messages only reach Hisn's hooks, and those are called by WebKit or ImageIO.
// An app can crash on purpose and with any stack it likes, so other people's apps never count either, except the few
// messaging apps that HisnMedia is made for.
#define H_CRASHES @"/var/mobile/Library/Logs/CrashReporter"
enum { WINDOW = 86400, LIMIT = 3 };                       // a person may retry a broken app only every few minutes

static BOOL isOurs(NSDictionary *image) {
    NSString *name = image[@"name"], *path = image[@"path"];
    return [@[@"HisnWeb.dylib", @"HisnMedia.dylib", @"HisnFix.dylib"] containsObject:name ?: @""] && [path isKindOfClass:NSString.class] && HPathInside(HRealPath(path), HJBRoot());
}
static BOOL isForeignApp(NSDictionary *report) {
    id path = report[@"procPath"], info = report[@"bundleInfo"];
    if (![path isKindOfClass:NSString.class] || ![path containsString:@"/var/containers/Bundle/Application/"]) return NO;
    id bundle = [info isKindOfClass:NSDictionary.class] ? info[@"CFBundleIdentifier"] : nil;
    return !bundle || ![HMediaBundles() containsObject:bundle];
}

// Code that already runs in a web page process can crash with any stack too, but Hisn starts before any page is opened.
static BOOL isLateWebCrash(NSDictionary *report) {
    id path = report[@"procPath"], from = report[@"procLaunch"], to = report[@"captureTime"];
    if (![path isKindOfClass:NSString.class] || ![[path lastPathComponent] hasPrefix:@"com.apple.WebKit.WebContent"]) return NO;
    NSDateFormatter *f = [NSDateFormatter new];
    f.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    f.dateFormat = @"yyyy-MM-dd HH:mm:ss.SSSS Z";
    NSDate *a = [from isKindOfClass:NSString.class] ? [f dateFromString:from] : nil, *b = [to isKindOfClass:NSString.class] ? [f dateFromString:to] : nil;
    return !a || !b || [b timeIntervalSinceDate:a] > 3;
}

BOOL HCrashIsOurStartup(NSData *report) { return HCrashPlace(report) != nil; }

NSString *HCrashPlace(NSData *report) {
    NSString *t = report ? [[NSString alloc] initWithData:report encoding:NSUTF8StringEncoding] : nil;
    if (!t) return nil;
    NSRange nl = [t rangeOfString:@"\n"];
    if (nl.location == NSNotFound) return nil;
    id d = [NSJSONSerialization JSONObjectWithData:[[t substringFromIndex:nl.location + 1] dataUsingEncoding:NSUTF8StringEncoding] options:0 error:NULL];
    if (![d isKindOfClass:NSDictionary.class] || isForeignApp(d) || isLateWebCrash(d)) return nil;
    NSArray *threads = d[@"threads"], *images = d[@"usedImages"];
    id idx = d[@"faultingThread"];
    if (![threads isKindOfClass:NSArray.class] || ![images isKindOfClass:NSArray.class] || ![idx isKindOfClass:NSNumber.class] || [idx unsignedIntegerValue] >= threads.count) return nil;
    id thread = threads[[idx unsignedIntegerValue]];
    NSArray *frames = [thread isKindOfClass:NSDictionary.class] ? thread[@"frames"] : nil;
    if (![frames isKindOfClass:NSArray.class]) return nil;
    BOOL ours = NO;
    NSString *place = nil;
    for (NSDictionary *f in frames) {
        if (![f isKindOfClass:NSDictionary.class] || ![f[@"imageIndex"] isKindOfClass:NSNumber.class]) continue;
        NSUInteger i = [f[@"imageIndex"] unsignedIntegerValue];
        NSDictionary *img = i < images.count && [images[i] isKindOfClass:NSDictionary.class] ? images[i] : nil;
        NSString *name = [img[@"name"] isKindOfClass:NSString.class] ? img[@"name"] : @"";
        // Frames go from the crash outwards, so the frame after ours is the caller.
        if (ours && ([name isEqual:@"dyld"] || [name isEqual:@"libdyld.dylib"])) return place;
        ours = isOurs(img);
        if (ours && !place) place = [NSString stringWithFormat:@"%@+0x%llx", name, [f[@"imageOffset"] isKindOfClass:NSNumber.class] ? [f[@"imageOffset"] unsignedLongLongValue] : 0ULL];
    }
    return nil;
}

int HCmdGuard(void) {
    if (!HNeedRoot()) return H_FAIL;
    if (!access(H_KILL.fileSystemRepresentation, F_OK)) return H_OK;
    time_t now = time(NULL);
    struct stat etc;
    // Reports older than the last `enable` or installation belong to an earlier problem. A time that is still to come
    // (the clock was ahead) says nothing.
    time_t since = MAX(now - WINDOW, stat(H_POLICY.fileSystemRepresentation, &etc) || etc.st_mtime > now ? 0 : etc.st_mtime);
    int n = 0;
    NSString *place = nil;
    for (NSString *f in [NSFileManager.defaultManager contentsOfDirectoryAtPath:H_CRASHES error:NULL]) @autoreleasepool {
        NSString *p = [H_CRASHES stringByAppendingPathComponent:f];
        struct stat st;
        if (![f containsString:@".ips"] || lstat(p.fileSystemRepresentation, &st) || !S_ISREG(st.st_mode) || st.st_mtime < since || st.st_mtime > now + 60) continue;
        NSString *here = HCrashPlace(HReadFile(p, 8 << 20, NULL));
        if (here) { n++; place = here; }
    }
    if (n < LIMIT) return H_OK;
    NSString *why = [NSString stringWithFormat:@"automatic: %d crashes while Hisn was starting\n%@\n", n, place], *e = nil;
    if (!HWriteAtomic(H_KILL, [why dataUsingEncoding:NSUTF8StringEncoding], &e)) { HErr(@"%@", e); return H_FAIL; }
    HErr(@"Hisn turned itself off: %d crashes while it was starting. Turn it on again with: hisnctl enable", n);
    return HCmdApply(0); // also lifts WebKit's lockdown preference
}
