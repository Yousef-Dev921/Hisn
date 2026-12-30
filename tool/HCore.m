#import <mach/machine.h>
#import <sys/mman.h>
#import <sys/stat.h>
#import <sys/sysctl.h>
#import <fcntl.h>
#import <unistd.h>
#import "HCore.h"
#import "../shared/hisn_fixes.h"

// Called for every CVE and version, so it allocates nothing. Anything that is not a number counts as 0.
NSComparisonResult HVersionCompare(NSString *a, NSString *b) {
    char x[64] = "", y[64] = "", *p = x, *q = y;
    if (![a getCString:x maxLength:sizeof x encoding:NSASCIIStringEncoding]) x[0] = 0;
    if (![b getCString:y maxLength:sizeof y encoding:NSASCIIStringEncoding]) y[0] = 0;
    while (*p || *q) {
        long m = strtol(p, &p, 10), n = strtol(q, &q, 10);
        if (m != n) return m < n ? NSOrderedAscending : NSOrderedDescending;
        while (*p && *p++ != '.') {}
        while (*q && *q++ != '.') {}
    }
    return NSOrderedSame;
}

HExposure HExposureOf(NSDictionary *cve, NSString *os) {
    NSString *absent = cve[@"absent"];
    if ([absent isKindOfClass:NSString.class] && absent.length && HVersionCompare(os, absent) != NSOrderedDescending) return HExposureAbsent;
    NSDictionary *fix = cve[@"fix"];
    if (![fix isKindOfClass:NSDictionary.class] || !fix.count) return HExposureUnknown;
    NSInteger major = os.integerValue;
    id same = fix[[NSString stringWithFormat:@"%ld", (long)major]];
    if ([same isKindOfClass:NSString.class])
        return HVersionCompare(os, same) == NSOrderedAscending ? HExposureOpen : HExposureFixed;
    for (id k in fix)
        if ([k isKindOfClass:NSString.class] && [k integerValue] > major) return HExposurePresumedOpen;
    // Only older majors: a main-line fix (x.0 to x.6) carried forward; a maintenance one (x.7+) proves nothing.
    for (id k in fix) {
        NSArray *v = [fix[k] isKindOfClass:NSString.class] ? [fix[k] componentsSeparatedByString:@"."] : @[];
        if (v.count && (v.count < 2 || [v[1] integerValue] <= 6)) return HExposureFixed;
    }
    return HExposureUnknown;
}

// One row per setting: its value at levels 1 to 4, and the mitigation that is on while it has the value `when`.
// A new switch needs a row here, a field in shared/hisn_policy.h with its default and reader in shared/hisn_policy.c, a row
// in HisnSwitches (prefs/HisnLogic.m) and a line in docs/DESIGN.md; the fixes of HisnFix come from their own list.
typedef struct { __unsafe_unretained NSString *key, *at[HISN_LEVELS], *when, *mitigation; HLib lib; } Setting;
static const Setting kSettings[] = {
    {@"web.jit",             {@"baseline", @"baseline", @"off", @"off"}, nil, nil, 0}, // three mitigations, see HMitigationStates
    {@"web.webgl",           {@"1", @"0", @"0", @"0"}, @"0", @"WEB_WEBGL_OFF",        HLibWeb | HLibWebGL},
    {@"web.webaudio",        {@"1", @"0", @"0", @"0"}, @"0", @"WEB_WEBAUDIO_OFF",     HLibWeb | HLibWebAudio},
    {@"web.webrtc",          {@"1", @"1", @"1", @"0"}, @"0", @"WEB_WEBRTC_OFF",       HLibWeb | HLibWebRTC},
    {@"web.mathml",          {@"1", @"1", @"1", @"0"}, nil,  nil,                     0},
    {@"web.xslt",            {@"0", @"0", @"0", @"0"}, @"0", @"WEB_XSLT_OFF",         HLibWeb},
    {@"web.extras",          {@"1", @"0", @"0", @"0"}, @"0", @"WEB_EXTRAS_OFF",       HLibWeb | HLibExtras},
    {@"web.sandbox",         {@"1", @"1", @"1", @"1"}, @"1", @"WEB_SANDBOX_IOKIT",    HLibWeb},
    {@"web.native_lockdown", {@"0", @"0", @"0", @"1"}, @"1", @"WEB_LDM_NATIVE",       HLibLockdown},
    {@"media.types",         {@"1", @"1", @"1", @"1"}, @"1", @"IMG_TYPE_ALLOWLIST",   HLibMedia},
    {@"media.types",         {@"1", @"1", @"1", @"1"}, @"1", @"WEB_PDF_OFF",          HLibWeb},   // PDF files as images in web pages
    {@"media.verify",        {@"1", @"1", @"1", @"1"}, @"1", @"IMG_VERIFY_WEBP",      HLibMedia},
    {@"media.verify",        {@"1", @"1", @"1", @"1"}, @"1", @"IMG_VERIFY_DNG",       HLibMedia},
    {@"msg.rare_previews",   {@"0", @"0", @"0", @"0"}, @"0", @"MSG_RARE_PREVIEW_OFF", HLibMedia},
    {@"lock.screen",         {@"0", @"0", @"0", @"1"}, @"1", @"LOCK_SCREEN_OFF",      HLibLockScreen},
    {@"airdrop.ask",         {@"0", @"1", @"1", @"1"}, @"1", @"AIRDROP_ASK",          HLibAirDrop},
#define X(id, name, key, mitigation, first, cve, since, fixed, program) {@key, {first <= 1 ? @"1" : @"0", first <= 2 ? @"1" : @"0", first <= 3 ? @"1" : @"0", @"1"}, @"1", @mitigation, HLibFix},
    HISN_FIX_LIST(X)
#undef X
};
enum { SETTINGS = sizeof kSettings / sizeof *kSettings };

NSArray<NSString *> *HPolicyKeys(void) {
    NSMutableArray *k = [NSMutableArray arrayWithObjects:@"enabled", @"level", nil];
    for (int i = 0; i < SETTINGS; i++) if (![k containsObject:kSettings[i].key]) [k addObject:kSettings[i].key];
    [k addObject:@"exclude"];
    return k;
}

// iOS 16.5 and macOS 27.3 know the switch; another iOS may not, or may have removed it. So its name is looked up in
// the program that reads it.
#ifndef HISN_SHARINGD
#define HISN_SHARINGD "/usr/libexec/sharingd"
#endif
BOOL HAirDropCanAsk(void) {
    static BOOL yes;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        static const char name[] = "DisableAutoAccept"; // with the final zero
        int fd = open(HISN_SHARINGD, O_RDONLY | O_CLOEXEC);
        struct stat st;
        void *m = fd >= 0 && !fstat(fd, &st) && st.st_size > 0 ? mmap(NULL, (size_t)st.st_size, PROT_READ, MAP_PRIVATE, fd, 0) : MAP_FAILED;
        if (fd >= 0) close(fd);
        if (m == MAP_FAILED) return;
        yes = memmem(m, (size_t)st.st_size, name, sizeof name) != NULL;
        munmap(m, (size_t)st.st_size);
    });
    return yes;
}
static BOOL missingHere(NSString *key) { return [key isEqual:@"airdrop.ask"] && !HAirDropCanAsk(); }

NSDictionary<NSString *, NSString *> *HLevelDefaults(NSInteger level) {
    if (level < 1 || level > HISN_LEVELS) level = 1;
    NSMutableDictionary *p = [@{@"enabled": @"1", @"level": [NSString stringWithFormat:@"%ld", (long)level], @"exclude": @""} mutableCopy];
    for (int i = 0; i < SETTINGS; i++) p[kSettings[i].key] = missingHere(kSettings[i].key) ? @"0" : kSettings[i].at[level - 1];
    return p;
}

static BOOL only(NSString *s, NSString *allowed) {
    NSCharacterSet *bad = [NSCharacterSet characterSetWithCharactersInString:allowed].invertedSet;
    return [s rangeOfCharacterFromSet:bad].location == NSNotFound;
}

NSString *HNormalizeValue(NSString *key, id raw) {
    if ([key isEqual:@"exclude"] && [raw isKindOfClass:NSArray.class]) {
        NSUInteger length = 0; // before joining: a small file can repeat one long text thousands of times
        for (id e in raw) if (![e isKindOfClass:NSString.class] || (length += [e length] + 1) > 4096) return nil;
        raw = [raw componentsJoinedByString:@","];
    }
    if ([raw isKindOfClass:NSNumber.class]) {
        double d = [raw doubleValue];
        if (d != (double)[raw integerValue]) return nil;
        raw = [NSString stringWithFormat:@"%ld", (long)[raw integerValue]];
    }
    if (![raw isKindOfClass:NSString.class]) return nil;
    NSString *v = raw;
    if ([key isEqual:@"exclude"]) {
        if (v.length > 4096) return nil;
        NSMutableArray *ids = [NSMutableArray array];
        for (NSString *part in [v componentsSeparatedByString:@","]) {
            NSString *p = [part stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
            if (!p.length) continue;
            if (p.length > 155 || !only(p, @"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.-_")) return nil;
            if (![ids containsObject:p]) [ids addObject:p];
        }
        v = [ids componentsJoinedByString:@","];
        return v.length <= 1000 ? v : nil; // limit of shared/hisn_policy.c
    }
    NSArray *allowed = [key isEqual:@"web.jit"] ? @[@"full", @"baseline", @"off"]
                     : [key isEqual:@"level"] ? @[@"1", @"2", @"3", @"4"]
                     : [HPolicyKeys() containsObject:key] ? @[@"0", @"1"] : @[];
    return [allowed containsObject:v] ? v : nil;
}

NSDictionary<NSString *, NSString *> *HBuildPolicy(NSDictionary *prefs, NSInteger forced, NSMutableArray *warnings) {
    NSInteger level = forced;
    if (!level && prefs[@"level"]) {
        level = [HNormalizeValue(@"level", prefs[@"level"]) integerValue];
        if (!level) [warnings addObject:@"level: value not allowed, using level 1"];
    }
    NSMutableDictionary *p = [HLevelDefaults(level ?: 1) mutableCopy];
    for (NSString *key in HPolicyKeys()) {
        if ([key isEqual:@"level"]) continue;
        id raw = prefs[[key stringByReplacingOccurrencesOfString:@"." withString:@"_"]];
        if (!raw) continue;
        NSString *v = HNormalizeValue(key, raw);
        if (v) p[key] = missingHere(key) ? @"0" : v;
        else [warnings addObject:[key stringByAppendingString:@": value not allowed, using the level default"]];
    }
    return p;
}

NSString *HSerializePolicy(NSDictionary<NSString *, NSString *> *policy) {
    NSMutableString *s = [NSMutableString stringWithString:@"# Written by hisnctl. Change settings, not this file.\nversion=1\n"];
    for (NSString *k in HPolicyKeys()) [s appendFormat:@"%@=%@\n", k, policy[k] ?: @""];
    return s;
}

NSDictionary<NSString *, NSString *> *HParsePolicy(NSData *data) {
    if (!data || data.length > 8192) return nil;
    NSString *text = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
    if (!text) return nil;
    NSMutableDictionary *raw = [NSMutableDictionary dictionary];
    for (NSString *line in [text componentsSeparatedByString:@"\n"]) {
        if (!line.length || [line hasPrefix:@"#"]) continue;
        NSRange eq = [line rangeOfString:@"="];
        if (eq.location == NSNotFound) return nil;
        raw[[line substringToIndex:eq.location]] = [line substringFromIndex:eq.location + 1];
    }
    if (![raw[@"version"] isEqual:@"1"]) return nil;
    NSString *level = HNormalizeValue(@"level", raw[@"level"]);
    if (!level) return nil;
    NSMutableDictionary *p = [HLevelDefaults(level.integerValue) mutableCopy];
    for (NSString *k in HPolicyKeys()) {
        if (!raw[k]) continue;
        NSString *v = HNormalizeValue(k, raw[k]);
        if (!v) return nil;
        p[k] = v;
    }
    return p;
}

static NSSet *alwaysAvailable(void) {
    static NSSet *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [NSSet setWithArray:@[@"SCAN_IOC", @"SCAN_PROC"]]; });
    return s;
}

static BOOL oneWebGL(NSString *os) { return HVersionCompare(os, @"17.0") != NSOrderedAscending; } // one switch for both versions, and one for WebGPU

// The functions that HisnWeb and HisnFix need, by their names in shared/hisn_symcache.c (the backup ones: tool/HSymbols.m).
// For the extras all of them count: a missing one may only have another name on this iOS, and then its feature is still there.
HLib HFunctionsIn(NSData *symbols, NSString *os) {
    NSString *t = symbols ? [[NSString alloc] initWithData:symbols encoding:NSASCIIStringEncoding] : nil;
    BOOL (^has)(NSString *) = ^(NSString *names) {
        for (NSString *n in [names componentsSeparatedByString:@" "]) if (![t containsString:n]) return NO;
        return YES;
    };
    HLib patches = (has(@"_commitStyles jsWebAnimation_effect 14JSWebAnimation9toWrapped setJSKeyframeEffect_target") ? HLibAnimation : 0) | (has(@"loadInSameDocument") ? HLibHistory : 0) |
        (has(@"setDrawingBufferColorSpace") ? HLibColor : 0) | (has(@"backup.files\n") ? HLibBackup : 0) | (has(@"backup.restore\n") ? HLibRestore : 0);
    if (!has(@"setBoolValueForKey") || (!has(@"updateSettingsGenerated updatePreferencesGenerated") && !has(@"17updatePreferences"))) return patches;
    return patches | (has(@"webGLEnabledKey") && has(oneWebGL(os) ? @"webGPUEnabledKey" : @"webGL2EnabledKey") ? HLibWebGL : 0) | (has(@"webAudioEnabledKey") ? HLibWebAudio : 0) | (has(@"peerConnectionEnabledKey") ? HLibWebRTC : 0) |
        ((HVersionCompare(os, @"26.0") != NSOrderedAscending || has(@"hyperlinkAuditingEnabledKey")) && // iOS 26 always allows link pings
         has(@"speechRecognitionEnabledKey broadcastChannelEnabledKey dataListElementEnabledKey directoryUploadEnabledKey offscreenCanvasEnabledKey offscreenCanvasInWorkersEnabledKey systemPreviewEnabledKey") &&
         (HVersionCompare(os, @"15.4") == NSOrderedAscending || has(@"webRTCEncodedTransformEnabledKey")) ? HLibExtras : 0);
}

NSDictionary<NSString *, NSString *> *HMitigationStates(NSDictionary *p, HLib installed, NSString *os) {
    NSMutableDictionary *s = [NSMutableDictionary dictionary];
    BOOL on = [p[@"enabled"] isEqual:@"1"];
    NSString *(^state)(BOOL, HLib) = ^(BOOL set, HLib needs) {
        HLib lacks = needs & ~installed;
        return !on || !set ? @"setting" : lacks & HLibFiles ? @"library" : lacks & HLibFunctions ? @"symbols" : lacks ? @"preference" : @"active";
    };
    for (NSString *m in alwaysAvailable()) s[m] = @"active";
    for (int i = 0; i < SETTINGS; i++) if (kSettings[i].mitigation) s[kSettings[i].mitigation] = state([p[kSettings[i].key] isEqual:kSettings[i].when], kSettings[i].lib);
    s[@"WEB_JIT_OPT_OFF"] = state(![p[@"web.jit"] isEqual:@"full"], HLibWeb);
    s[@"WEB_JIT_OFF"] = s[@"WEB_WASM_OFF"] = state([p[@"web.jit"] isEqual:@"off"], HLibWeb);
    // From here on iOS and the apps set the list themselves, so Hisn leaves it alone (shared/hisn_imageio.c).
    if (HVersionCompare(os, @"17.2") != NSOrderedAscending) s[@"IMG_TYPE_ALLOWLIST"] = @"ios";
    if (!HHasLockdown(os)) s[@"WEB_LDM_NATIVE"] = @"ios";
#define X(id, name, key, mitigation, first, cve, since, fixed, program) if (!hisn_fix_needed(since, fixed, os.UTF8String)) s[@mitigation] = @"ios"; // Apple's own fix is there
    HISN_FIX_LIST(X)
#undef X
    // These patches hook private WebKit functions or methods of Apple's backup service, which hisnctl must have found on this iOS.
    static const struct { NSString *mitigation; HLib function; } private[] = {{@"WEB_ANIMATION", HLibAnimation}, {@"WEB_HISTORY", HLibHistory}, {@"WEB_COLOR", HLibColor}, {@"BACKUP_FILES", HLibBackup}, {@"BACKUP_RESTORE_OFF", HLibRestore}};
    for (size_t i = 0; i < sizeof private / sizeof *private; i++) if ([s[private[i].mitigation] isEqual:@"active"] && !(installed & private[i].function)) s[private[i].mitigation] = @"symbols";
    // iOS 15 cannot refuse PDF as an image and has no sandbox switch for IOKit; from 17.0 on, Apple's profile always denies IOKit.
    if (HVersionCompare(os, @"16.0") == NSOrderedAscending) s[@"WEB_SANDBOX_IOKIT"] = s[@"WEB_PDF_OFF"] = @"ios";
    if (HVersionCompare(os, @"17.0") != NSOrderedAscending) s[@"WEB_SANDBOX_IOKIT"] = @"active";
    return s;
}
NSSet<NSString *> *HActiveMitigations(NSDictionary *p, HLib installed, NSString *os) {
    return [NSSet setWithArray:[HMitigationStates(p, installed, os) allKeysForObject:@"active"]];
}
BOOL HHasLockdown(NSString *os) { return HVersionCompare(os, @"16.0") != NSOrderedAscending; }

// What a level stands on. Not limited to this iOS version: a protection that does not exist here must be missed, or the
// status would claim too much. On 17.0 every implemented id is available, or Apple has fixed the bug ("ios").
static NSSet *neededAt(NSSet *m, NSInteger level) {
    static NSSet *all[HISN_LEVELS + 1];
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        for (NSInteger l = 1; l <= HISN_LEVELS; l++) {
            NSDictionary *s = HMitigationStates(HLevelDefaults(l), HLibAll, @"17.0");
            all[l] = [NSSet setWithArray:[[s allKeysForObject:@"active"] arrayByAddingObjectsFromArray:[s allKeysForObject:@"ios"]]];
        }
    });
    NSMutableSet *n = [m mutableCopy];
    [n intersectSet:all[level] ?: [NSSet set]];
    return n;
}

NSString *HEffectiveStatus(NSDictionary *cve, NSDictionary *policy, NSSet *active) {
    NSArray *ml = [cve[@"m"] isKindOfClass:NSArray.class] ? cve[@"m"] : @[];
    NSDictionary *s = [cve[@"s"] isKindOfClass:NSDictionary.class] ? cve[@"s"] : @{};
    NSSet *m = [NSSet setWithArray:ml];
    NSInteger level = [policy[@"level"] integerValue];
    BOOL implemented = [neededAt(m, HISN_LEVELS) isEqualToSet:m]; // an unknown id proves nothing
    for (NSInteger l = HISN_LEVELS; l >= 1 && implemented; l--) {
        NSSet *need = neededAt(m, l);
        if (![need isSubsetOfSet:active]) continue;
        // A stricter level counts only when an override really turned its mitigation on.
        if (l > level && [need isEqualToSet:neededAt(m, level)]) continue;
        id v = s[[NSString stringWithFormat:@"%ld", (long)l]];
        if ([v isEqual:@"detect"]) return v;
        // Something that works on this iOS version must stand behind a claim of protection. "general" claims none for
        // the CVE, only that a part or a compiler is off, and that has to be true as well.
        if (![@[@"blocked", @"repaired", @"reduced", @"general"] containsObject:v ?: @""] || [need isSubsetOfSet:alwaysAvailable()]) break;
        return v;
    }
    return [m intersectsSet:[NSSet setWithArray:@[@"SCAN_IOC", @"SCAN_PROC"]]] ? @"detect" : @"none";
}

BOOL HPathInside(NSString *path, NSString *dir) {
    if (!path.length || !dir.length) return NO;
    while (dir.length > 1 && [dir hasSuffix:@"/"]) dir = [dir substringToIndex:dir.length - 1];
    return [path isEqual:dir] || [path hasPrefix:[dir stringByAppendingString:@"/"]];
}

NSDictionary<NSString *, NSString *> *HStateParts(NSString *state) {
    NSMutableDictionary *v = [NSMutableDictionary dictionary];
    for (NSString *part in [state componentsSeparatedByString:@";"]) {
        NSRange eq = [part rangeOfString:@"="];
        if (eq.location != NSNotFound) v[[part substringToIndex:eq.location]] = [part substringFromIndex:eq.location + 1];
    }
    return v;
}

static BOOL is(NSDictionary *policy, NSString *key, NSString *value) { return [policy[key] isEqual:value]; }

enum { IMAGE_HOOKS = 7 }; // hook() calls in shared/hisn_imageio.c; the test counts them

NSArray<NSString *> *HStateFailures(NSDictionary *p, NSString *state, BOOL web) {
    NSDictionary *v = HStateParts(state);
    NSMutableArray *out = [NSMutableArray array];
    if ([v[@"policy"] isEqual:@"default"]) [out addObject:@"policy"];
    if (web && ![v[@"features"] isEqual:@"ok"]) [out addObject:@"features"];
    else if (web && is(p, @"web.extras", @"0") && v[@"extras"] && ![v[@"extras"] integerValue]) [out addObject:@"extras"];
    if (web && [v[@"shared"] isEqual:@"UNAVAILABLE"]) [out addObject:@"shared"];
    if (web && [v[@"fonts"] isEqual:@"UNAVAILABLE"]) [out addObject:@"fonts"];
    if (web && [v[@"pdf"] isEqual:@"UNAVAILABLE"]) [out addObject:@"pdf"];
    if (web && is(p, @"web.sandbox", @"1") && ![@[@"denied", @"system", @"none"] containsObject:v[@"iokit"] ?: @""]) [out addObject:@"iokit"];
    if (web && is(p, @"web.xslt", @"0") && ![v[@"xslt"] isEqual:@"off"]) [out addObject:@"xslt"];
    if ([v[@"types"] integerValue] < 0) [out addObject:@"types"];
    if (is(p, @"media.verify", @"1") && [v[@"hooks"] integerValue] < IMAGE_HOOKS) [out addObject:@"hooks"];
    if ([v[@"msg"] integerValue] < 0) [out addObject:@"msg"];
    return out;
}

// Does the web part of the state text belong to other settings?
static BOOL webDiffers(NSDictionary *p, NSDictionary *v, NSString *os) {
    if (!v[@"features"] || ![v[@"jit"] isEqual:p[@"web.jit"]]) return YES;
    // The library names these only when the policy asks for them.
    if ((v[@"shared"] != nil) != is(p, @"web.native_lockdown", @"1") || (v[@"pdf"] != nil) != is(p, @"media.types", @"1") || (v[@"iokit"] != nil) != is(p, @"web.sandbox", @"1") || (v[@"xslt"] != nil) != is(p, @"web.xslt", @"0")) return YES;
    // off: how many of WebKit's switches were turned off. WebGL has two: one for each version up to iOS
    // 16, then one for both and one for WebGPU. MathML has none before 15.4.
    NSInteger off = is(p, @"web.webgl", @"0") * 2 + is(p, @"web.webaudio", @"0") + is(p, @"web.webrtc", @"0") + (is(p, @"web.mathml", @"0") && HVersionCompare(os, @"15.4") != NSOrderedAscending);
    BOOL extras = is(p, @"web.extras", @"0");
    if (![v[@"features"] isEqual:@"ok"]) return !off && !extras;
    return [v[@"off"] integerValue] != off || ([v[@"extras"] integerValue] && !extras);
}

NSString *HStateProblem(NSDictionary *p, NSString *state, NSString *os, BOOL web, BOOL on) {
    if (!on) return [state isEqual:web ? @"off" : @""] ? nil : @"outdated";
    NSDictionary *v = HStateParts(state);
    if (!v[@"types"] || !v[@"hooks"]) return @"outdated"; // "off", or started while excluded
    if (![v[@"policy"] isEqual:@"default"]) {
        if (web && webDiffers(p, v, os)) return @"outdated";
        // types=2: iOS or the app has its own list, whatever the setting says.
        NSInteger types = [v[@"types"] integerValue], msg = [v[@"msg"] integerValue];
        if (types != 2 && (types != 0) != is(p, @"media.types", @"1")) return @"outdated";
        if ([v[@"hooks"] integerValue] && !is(p, @"media.verify", @"1")) return @"outdated";
        // Only the iMessage attachment service has this part: 1 checks files, 2 also refuses rare previews, -1 failed.
        if (msg > 0 && (msg == 2) != is(p, @"msg.rare_previews", @"0")) return @"outdated";
    }
    return HStateFailures(p, state, web).count ? @"partial" : nil;
}

// "__ZN7WebCore11FrameLoader18loadInSameDocumentE..." -> "FrameLoader.loadInSameDocument"; WebKit's switches without the class.
static NSString *shortName(NSString *symbol) {
    NSScanner *scan = [NSScanner scannerWithString:symbol];
    NSMutableArray<NSString *> *parts = [NSMutableArray array];
    if (![scan scanString:@"__ZN" intoString:NULL]) return symbol;
    for (int n; ; ) {
        [scan scanString:@"L" intoString:NULL];
        if (![scan scanInt:&n] || n <= 0 || (NSUInteger)n > symbol.length - scan.scanLocation) break;
        [parts addObject:[symbol substringWithRange:NSMakeRange(scan.scanLocation, (NSUInteger)n)]];
        scan.scanLocation += (NSUInteger)n;
    }
    if (parts.count < 2) return parts.lastObject ?: symbol;
    NSString *owner = parts[parts.count - 2];
    return [@[@"WebPreferencesKey", @"WebCore", @"WebKit"] containsObject:owner] ? parts.lastObject : [NSString stringWithFormat:@"%@.%@", owner, parts.lastObject];
}

// A count that another process wrote, within what tests/compat/reports.py reads.
static NSUInteger bounded(long long n) { return (NSUInteger)MIN(MAX(n, 0LL), 999999LL); }

NSArray<NSString *> *HReportLines(NSDictionary *f) {
    NSDictionary *p = f[@"policy"], *states = HMitigationStates(p, [f[@"installed"] unsignedIntegerValue], f[@"os"]);
    NSMutableArray *lines = [NSMutableArray arrayWithObject:@"Hisn report 1"];
    void (^add)(NSString *, NSArray *) = ^(NSString *name, NSArray *words) { if (words.count) [lines addObject:[NSString stringWithFormat:@"%@ %@", name, [words componentsJoinedByString:@" "]]]; };
    add(@"hisn", @[f[@"hisn"]]);
    add(@"ios", @[f[@"os"], f[@"build"]]);
    add(@"device", @[f[@"model"], f[@"cpu"]]);
    add(@"jailbreak", @[f[@"jailbreak"]]);
    add(@"state", @[f[@"state"]]);
    NSMutableArray *settings = [NSMutableArray arrayWithObject:[@"level=" stringByAppendingString:p[@"level"]]];
    for (NSString *k in HPolicyKeys()) {
        if ([k isEqual:@"level"] || [k isEqual:@"enabled"]) continue;
        if ([k isEqual:@"exclude"]) { if ([p[k] length]) [settings addObject:[NSString stringWithFormat:@"exclude=%lu", (unsigned long)[p[k] componentsSeparatedByString:@","].count]]; }
        else if (![p[k] isEqual:HLevelDefaults([p[@"level"] integerValue])[k]]) [settings addObject:[NSString stringWithFormat:@"%@=%@", k, p[k]]];
    }
    add(@"settings", settings);
    add(@"unapplied", f[@"unapplied"]);
    // higher: what a higher level would not find here. Most users are at level 1, and their report should say this too.
    NSDictionary *all = HMitigationStates(HLevelDefaults(HISN_LEVELS), [f[@"installed"] unsignedIntegerValue], f[@"os"]);
    NSMutableArray *works = [NSMutableArray array], *not = [NSMutableArray array], *higher = [NSMutableArray array];
    for (NSString *m in [states.allKeys sortedArrayUsingSelector:@selector(compare:)]) {
        if ([alwaysAvailable() containsObject:m]) continue;
        if ([states[m] isEqual:@"active"]) [works addObject:m];
        else if (![states[m] isEqual:@"setting"]) [not addObject:[NSString stringWithFormat:@"%@=%@", m, states[m]]];
        else if (([all[m] isEqual:@"symbols"] || [all[m] isEqual:@"library"])) [higher addObject:[NSString stringWithFormat:@"%@=%@", m, all[m]]];
    }
    add(@"works", works);
    add(@"not", not);
    add(@"higher", higher);
    NSMutableArray *missing = [NSMutableArray array], *fixes = [NSMutableArray array], *without = [NSMutableArray array], *refused = [NSMutableArray array];
    for (NSString *n in f[@"missing"]) [missing addObject:shortName(n)];
    add(@"missing", missing);
    for (NSDictionary *x in f[@"fixes"]) {
        if (![x[@"on"] boolValue]) continue;
        [fixes addObject:[NSString stringWithFormat:@"%@=%@/%@/%@", x[@"key"], x[@"covered"], x[@"waiting"], x[@"failed"]]];
        // Its only program does not have HisnFix although it started after it was there; the line "fixes" says 0 for it.
        if ([x[@"without"] integerValue] && [f[@"installed"] unsignedIntegerValue] & HLibFix) [without addObject:x[@"key"]];
        // msg.resend and lock.usb refuse only what an attack asks for, and the report is public; `verify` shows their counts.
        NSUInteger no = [@[@"msg.resend", @"lock.usb"] containsObject:x[@"key"]] ? 0 : bounded([x[@"refused"] longLongValue]);
        if (no) [refused addObject:[NSString stringWithFormat:@"%@=%lu", x[@"key"], (unsigned long)no]];
    }
    add(@"fixes", fixes);
    add(@"fix-not-loaded", without);
    // The names are fixed (HVerify): the two network services of iOS. Not beside a missing file, which is already said.
    add(@"services-without-fix", [f[@"installed"] unsignedIntegerValue] & HLibFix ? f[@"bare"] : nil);
    NSMutableSet *trouble = [NSMutableSet set];
    NSMutableArray *blocked = [NSMutableArray array];
    // Where web/HisnWeb.c asks Apple's function about each web font: if that fails there, no web font is made.
    BOOL asksFonts = HVersionCompare(f[@"os"], @"16.4") != NSOrderedAscending && HVersionCompare(f[@"os"], @"17.0") == NSOrderedAscending;
    for (NSString *line in @[@"pages", @"messages", @"apps"]) { // apps: Mail and other messengers, only as a number
        NSCountedSet *n = [NSCountedSet set];
        NSUInteger pictures = 0;
        for (NSDictionary *r in f[@"rows"]) {
            if (![line isEqual:[r[@"kind"] isEqual:@"web"] ? @"pages" : [r[@"bundle"] hasPrefix:@"com.apple.MobileSMS"] || [r[@"bundle"] hasPrefix:@"com.apple.imtranscoding"] ? @"messages" : @"apps"]) continue;
            [n addObject:r[@"result"]];
            NSMutableArray *failed = [NSMutableArray arrayWithArray:r[@"problems"]];
            // The result "partial" hides writable code. A process without the policy has its own JIT setting.
            if ([r[@"result"] isEqual:@"partial"] && [r[@"writable_code_regions"] integerValue] > 0 && ![failed containsObject:@"policy"]) [failed addObject:@"rwx"];
            if (asksFonts && [HStateParts(r[@"state"])[@"fonts"] isEqual:@"off"]) [failed addObject:@"every-web-font-refused"];
            if ([r[@"mismatch"] boolValue]) [failed addObject:@"settings-mismatch"];
            // None of the image hooks, not even the first one, which the others need.
            if ([failed containsObject:@"hooks"] && [HStateParts(r[@"state"])[@"hooks"] isEqual:@"0"]) [failed addObject:@"no-image-hook"];
            for (NSString *part in failed) [trouble addObject:[NSString stringWithFormat:@"%@.%@", line, part]];
            pictures = bounded((long long)(pictures + bounded([r[@"rejected_images"] longLongValue])));
        }
        if (pictures) [blocked addObject:[NSString stringWithFormat:@"pictures.%@=%lu", line, (unsigned long)pictures]];
        NSMutableArray *words = [NSMutableArray array];
        for (NSString *result in [n.allObjects sortedArrayUsingSelector:@selector(compare:)]) [words addObject:[NSString stringWithFormat:@"%@=%lu", result, (unsigned long)[n countForObject:result]]];
        add(line, words.count || [line isEqual:@"apps"] ? words : @[@"none"]);
    }
    add(@"trouble", [trouble.allObjects sortedArrayUsingSelector:@selector(compare:)]);
    [blocked addObjectsFromArray:refused];
    add(@"blocked", blocked.count ? blocked : @[@"none"]); // always there: a report without it is of an older Hisn, or cut
    if ([f[@"services"] integerValue]) add(@"services", @[[NSString stringWithFormat:@"old=%@", f[@"services"]]]);
    return lines;
}

NSString *HProcessor(void) {
    cpu_subtype_t sub = 0; size_t n = sizeof sub;
    return !sysctlbyname("hw.cpusubtype", &sub, &n, NULL, 0) && (sub & ~CPU_SUBTYPE_MASK) == CPU_SUBTYPE_ARM64E ? @"arm64e" : @"arm64";
}

// MARK: what the package covers, and where it is confirmed

static const struct { const char *first, *last; HChip from, to; } kSupport[] = {
#define X(first, last, from, to) {first, last, from, to},
    HISN_SUPPORT_LIST(X)
#undef X
};
enum { SUPPORTED = sizeof kSupport / sizeof *kSupport };

static NSInteger modelNumber(NSString *model) { // 14 for iPhone14,7; 0: not the name of an iPhone, iPad or iPod
    NSRange digits = [model rangeOfCharacterFromSet:NSCharacterSet.decimalDigitCharacterSet];
    BOOL device = [model hasPrefix:@"iPhone"] || [model hasPrefix:@"iPad"] || [model hasPrefix:@"iPod"];
    return device && digits.location != NSNotFound ? [model substringFromIndex:digits.location].integerValue : 0;
}

HChip HChipOf(NSString *model, NSString *cpu) {
    if (![cpu isEqual:@"arm64e"]) return HChipA11;
    NSInteger n = modelNumber(model);
    return n && n <= HISN_A13_MODEL ? HChipA13 : HChipNewer;
}

static BOOL inRange(NSString *os, int i) {
    return HVersionCompare(os, @(kSupport[i].first)) != NSOrderedAscending && HVersionCompare(os, @(kSupport[i].last)) != NSOrderedDescending;
}

static BOOL covered(NSString *os, HChip chip) {
    for (int i = 0; i < SUPPORTED; i++) if (inRange(os, i) && chip >= kSupport[i].from && chip <= kSupport[i].to) return YES;
    return NO;
}

BOOL HSupportCovers(NSString *os, NSString *model, NSString *cpu) {
    if ([cpu isEqual:@"arm64e"] && !modelNumber(model)) return covered(os, HChipA13) || covered(os, HChipNewer);
    return covered(os, HChipOf(model, cpu));
}

NSArray<NSString *> *HSupportRanges(HChip chip) {
    NSMutableArray<NSArray<NSString *> *> *spans = [NSMutableArray array];
    for (int i = 0; i < SUPPORTED; i++) {
        if (chip < kSupport[i].from || chip > kSupport[i].to) continue;
        NSArray<NSString *> *last = spans.lastObject;
        if (last && last[1].integerValue == @(kSupport[i].first).integerValue) spans[spans.count - 1] = @[last[0], @(kSupport[i].last)]; // goes on in the same major version
        else [spans addObject:@[@(kSupport[i].first), @(kSupport[i].last)]];
    }
    NSMutableArray *out = [NSMutableArray array];
    for (NSArray *span in spans) [out addObject:[span componentsJoinedByString:@"–"]];
    return out;
}

// The lines of db/devices.json that have a version and a processor type.
static NSArray<NSDictionary *> *cells(id devices) {
    id all = [devices isKindOfClass:NSDictionary.class] ? devices[@"devices"] : nil;
    NSMutableArray *out = [NSMutableArray array];
    for (id d in [all isKindOfClass:NSArray.class] ? all : @[])
        if ([d isKindOfClass:NSDictionary.class] && [d[@"ios"] isKindOfClass:NSString.class] && [d[@"cpu"] isKindOfClass:NSString.class]) [out addObject:d];
    return out;
}
static BOOL isConfirmed(NSDictionary *d) { return [d[@"confirmed"] isEqual:@YES]; }
static BOOL hasProblem(NSDictionary *d) { return [d[@"problems"] isKindOfClass:NSArray.class] && [d[@"problems"] count]; }
static NSString *hisnOf(NSDictionary *d) { return [d[@"hisn"] isKindOfClass:NSString.class] ? d[@"hisn"] : nil; }
static NSInteger topLevel(NSDictionary *d) {
    NSInteger top = 0;
    for (id n in [d[@"levels"] isKindOfClass:NSArray.class] ? d[@"levels"] : @[]) if ([n isKindOfClass:NSNumber.class]) top = MAX(top, [n integerValue]);
    return top;
}

@implementation HSupport
- (BOOL)confirmed { return _state == HSupportTested || _state == HSupportReported; }
@end

HSupport *HSupportOf(id devices, NSString *os, NSString *build, NSString *model, NSString *cpu, NSString *hisn) {
    HSupport *s = [HSupport new];
    NSDictionary *now = nil, *before = nil; // the line of this Hisn, and the newest confirmation of another one
    for (NSDictionary *d in cells(devices)) {
        if (![d[@"cpu"] isEqual:cpu]) continue;
        if (isConfirmed(d)) s.chipConfirmed = YES;
        if (HVersionCompare(d[@"ios"], os) != NSOrderedSame) continue;
        if ([hisnOf(d) isEqual:hisn]) now = d;
        else if (isConfirmed(d) && hisnOf(d) && (!before || HVersionCompare(hisnOf(d), hisnOf(before)) == NSOrderedDescending)) before = d;
    }
    BOOL developer = isConfirmed(now) && [now[@"developer"] isEqual:hisn];
    if (!HSupportCovers(os, model, cpu)) s.state = HSupportOutside;
    else if (build && [[NSPredicate predicateWithFormat:@"SELF MATCHES %@", @HISN_BETA_BUILD] evaluateWithObject:build]) s.state = HSupportBeta;
    else if (hasProblem(now)) { s.state = HSupportProblem; s.tested = developer; } // the developer's test stays, shown with it
    else if (isConfirmed(now)) s.state = developer ? HSupportTested : HSupportReported;
    else if (before) s.state = HSupportOlder;
    else s.state = HSupportUnconfirmed;
    if (s.state == HSupportOlder) s.older = hisnOf(before);
    if (s.confirmed || s.tested || s.state == HSupportOlder) s.level = topLevel(s.state == HSupportOlder ? before : now);
    return s;
}

NSString *HSupportText(HSupport *s) {
    switch (s.state) {
        case HSupportOutside: return @"not covered by this Hisn";
        case HSupportBeta: return @"a beta, which cannot be confirmed";
        case HSupportProblem: return s.tested ? @"tested by the developer, but a problem was reported" : @"a problem was reported";
        case HSupportTested: return @"confirmed, tested by the developer";
        case HSupportReported: return @"confirmed by users with this processor type";
        case HSupportOlder: return [NSString stringWithFormat:@"confirmed with Hisn %@, not with this version", s.older];
        case HSupportUnconfirmed: break;
    }
    return @"not confirmed";
}

NSArray<NSString *> *HSupportConfirmed(id devices, HChip chip, NSString *hisn) {
    NSString *cpu = chip == HChipA11 ? @"arm64" : @"arm64e";
    NSMutableDictionary<NSString *, NSString *> *with = [NSMutableDictionary dictionary]; // iOS version: the Hisn confirmed on it
    for (NSDictionary *d in cells(devices)) {
        NSString *v = d[@"ios"], *by = hisnOf(d), *have = with[v];
        if (!isConfirmed(d) || !by || ![d[@"cpu"] isEqual:cpu] || !covered(v, chip)) continue;
        if (!have || [by isEqual:hisn] || (![have isEqual:hisn] && HVersionCompare(by, have) == NSOrderedDescending)) with[v] = by;
    }
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *v in [with.allKeys sortedArrayUsingComparator:^(NSString *a, NSString *b) { return HVersionCompare(a, b); }])
        [out addObject:[with[v] isEqual:hisn] ? v : [NSString stringWithFormat:@"%@ (Hisn %@)", v, with[v]]];
    return out;
}

NSArray<NSString *> *HSupportProblems(id devices, HChip chip, NSString *hisn) {
    NSString *cpu = chip == HChipA11 ? @"arm64" : @"arm64e";
    NSMutableArray<NSString *> *out = [NSMutableArray array];
    for (NSDictionary *d in cells(devices))
        if ([d[@"cpu"] isEqual:cpu] && [hisnOf(d) isEqual:hisn] && hasProblem(d) && covered(d[@"ios"], chip)) [out addObject:d[@"ios"]];
    return [out sortedArrayUsingComparator:^(NSString *a, NSString *b) { return HVersionCompare(a, b); }];
}
