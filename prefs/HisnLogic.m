#import "HisnLogic.h"
#import "../shared/hisn_fixes.h"

const HisnSwitch HisnSwitches[] = {
    {@"web.webgl",           @"ADV_ALLOWED", nil,       @"WEB_WEBGL_OFF"},
    {@"web.webaudio",        @"ADV_ALLOWED", nil,       @"WEB_WEBAUDIO_OFF"},
    {@"web.webrtc",          @"ADV_ALLOWED", nil,       @"WEB_WEBRTC_OFF"},
    {@"web.xslt",            @"ADV_ALLOWED", @"xslt",   @"WEB_XSLT_OFF"},
    {@"web.mathml",          @"ADV_ALLOWED", nil,       nil},
    {@"web.extras",          @"ADV_ALLOWED", @"extras", @"WEB_EXTRAS_OFF"},
    {@"msg.rare_previews",   @"ADV_ALLOWED", @"msg",    @"MSG_RARE_PREVIEW_OFF"},
    {@"web.sandbox",         @"ADV_EXTRA",   @"iokit",  @"WEB_SANDBOX_IOKIT"},
    {@"web.native_lockdown", @"ADV_EXTRA",   @"shared", @"WEB_LDM_NATIVE"},
    {@"airdrop.ask",         @"ADV_EXTRA",   nil,       @"AIRDROP_ASK"},
    {@"lock.screen",         @"ADV_EXTRA",   nil,       @"LOCK_SCREEN_OFF"},
    {@"media.types",         @"ADV_IMAGES",  @"types",  @"IMG_TYPE_ALLOWLIST WEB_PDF_OFF"},
    {@"media.verify",        @"ADV_IMAGES",  @"hooks",  @"IMG_VERIFY_WEBP IMG_VERIFY_DNG"},
#define X(id, name, key, mitigation, first, cve, since, fixed, program) {@key, @"ADV_FIXES", nil, @mitigation},
    HISN_FIX_LIST(X)
#undef X
};
const NSUInteger HisnSwitchCount = sizeof HisnSwitches / sizeof *HisnSwitches;

NSArray<NSString *> *HisnChoiceKeys(void) {
    NSMutableArray *k = [NSMutableArray arrayWithObject:@"web.jit"];
    for (NSUInteger i = 0; i < HisnSwitchCount; i++) [k addObject:HisnSwitches[i].key];
    return k;
}

NSArray<NSString *> *HisnFixKeys(void) {
    return @[
#define X(id, name, key, mitigation, first, cve, since, fixed, program) @key,
        HISN_FIX_LIST(X)
#undef X
    ];
}

BOOL HisnFixNeeded(NSString *policyKey, NSString *version) {
#define X(id, name, key, mitigation, first, cve, since, fixed, program) if ([policyKey isEqual:@key]) return hisn_fix_needed(since, fixed, version.UTF8String ?: "");
    HISN_FIX_LIST(X)
#undef X
    return YES;
}

HisnHere HisnProtectionHere(NSString *name, NSString *version, BOOL airDropCanAsk) {
#define X(id, label, key, mitigation, first, cve, since, fixed, program) if ([name isEqual:@mitigation]) return hisn_fix_needed(since, fixed, version.UTF8String ?: "") ? HisnHereYes : HisnHereNotNeeded;
    HISN_FIX_LIST(X)
#undef X
    BOOL (^from)(NSString *) = ^BOOL(NSString *first) { return HVersionCompare(version, first) != NSOrderedAscending; };
    if ([name isEqual:@"WEB_SANDBOX_IOKIT"]) return from(@"17.0") ? HisnHereByIOS : from(@"16.0") ? HisnHereYes : HisnHereUnavailable;
    if ([name isEqual:@"IMG_TYPE_ALLOWLIST"]) return from(@"17.2") ? HisnHerePartly : HisnHereYes;
    if ([name isEqual:@"WEB_PDF_OFF"]) return from(@"16.0") ? HisnHereYes : HisnHereUnavailable;
    if ([name isEqual:@"WEB_LDM_NATIVE"]) return HHasLockdown(version) ? HisnHereYes : HisnHereUnavailable;
    if ([name isEqual:@"web.mathml"]) return from(@"15.4") ? HisnHereYes : HisnHereUnavailable;
    if ([name isEqual:@"AIRDROP_ASK"]) return airDropCanAsk ? HisnHereYes : HisnHereUnavailable;
    return HisnHereYes;
}

NSArray<NSArray<NSString *> *> *HisnExceptions(NSString *version, BOOL airDropCanAsk) {
    NSMutableArray *out = [NSMutableArray array];
    void (^line)(NSString *, NSString *, NSString *) = ^(NSString *title, NSString *name, NSString *note) {
        NSString *value = @{@(HisnHereNotNeeded): @"SP_NOT_NEEDED", @(HisnHereByIOS): @"SP_BY_IOS", @(HisnHerePartly): @"SP_PARTLY",
                            @(HisnHereUnavailable): @"SP_UNAVAILABLE"}[@(HisnProtectionHere(name, version, airDropCanAsk))];
        if (value) [out addObject:@[title, value, note]];
    };
    for (NSUInteger i = 0; i < HisnSwitchCount; i++) {
        NSString *key = HisnSwitches[i].key;
        if ([key isEqual:@"media.types"]) { // two things under one switch
            line(HisnTitleKey(key), @"IMG_TYPE_ALLOWLIST", @"MEDIA_TYPES_SUB_17");
            line(@"SP_PDF", @"WEB_PDF_OFF", @"SP_PDF_SUB");
        } else line(HisnTitleKey(key), HisnSwitches[i].mitigations ?: key, @"");
    }
    return out;
}

// The same rule as gaps() in tests/compat/reports.py: a setting that is the same at every level is off, or the JIT is full.
BOOL HisnWeakerThanLevel1(NSDictionary *policy) {
    NSDictionary *low = HLevelDefaults(1), *high = HLevelDefaults(HISN_LEVELS);
    for (NSString *key in HisnChoiceKeys()) {
        if ([key isEqual:@"airdrop.ask"]) continue; // off at level 1, so it cannot be weaker; without iOS's switch it is off everywhere
        NSString *value = policy[key] ?: low[key];
        if (![value isEqual:low[key]] && ([low[key] isEqual:high[key]] || [value isEqual:@"full"])) return YES;
    }
    return NO;
}

BOOL HisnSwitchHere(NSString *key, NSString *version) {
    NSString *name = @{@"web.sandbox": @"WEB_SANDBOX_IOKIT", @"web.native_lockdown": @"WEB_LDM_NATIVE", @"web.mathml": @"web.mathml", @"airdrop.ask": @"AIRDROP_ASK"}[key];
    return !name || HisnProtectionHere(name, version, HAirDropCanAsk()) == HisnHereYes;
}

NSString *HisnIconFor(NSString *key) {
    return @{@"web.jit": @"web.speed", @"web.webgl": @"web.cube", @"web.webaudio": @"web.audio", @"web.webrtc": @"web.calls", @"web.xslt": @"file.code", @"web.mathml": @"math", @"web.extras": @"web.rare",
             @"msg.rare_previews": @"pass", @"web.sandbox": @"chip", @"web.native_lockdown": @"web.lock", @"lock.screen": @"phone.lock", @"airdrop.ask": @"drop.ask", @"media.types": @"picture.common", @"media.verify": @"picture.check",
             @"net.tls_leaf": @"certificate", @"net.brotli": @"squeeze", @"text.glyphs": @"letter", @"web.animation": @"web.motion", @"web.history": @"web.back", @"web.color": @"web.brush", @"backup.files": @"data.lock", @"backup.restore": @"phone.down", @"msg.resend": @"bubble.again", @"lock.usb": @"plug", @"media.models": @"file.cube"}[key] ?: @"switches"; // a new setting works without an icon of its own, but the test asks for one
}

NSString *HisnTitleKey(NSString *key) { return [key stringByReplacingOccurrencesOfString:@"." withString:@"_"].uppercaseString; }

NSString *HisnSubKey(NSString *key, NSString *version) {
    if ([key isEqual:@"media.types"] && HVersionCompare(version, @"17.2") != NSOrderedAscending) return @"MEDIA_TYPES_SUB_17"; // only PDF is left to block there
    return [HisnTitleKey(key) stringByAppendingString:@"_SUB"];
}

NSString *HisnTitleKeyForFailure(NSString *failure) {
    for (NSUInteger i = 0; i < HisnSwitchCount; i++) if ([HisnSwitches[i].failure isEqual:failure]) return HisnTitleKey(HisnSwitches[i].key);
    if ([HisnFixKeys() containsObject:failure]) return HisnTitleKey(failure);
    // Parts without a switch of their own.
    return @{@"jit": @"WEB_JIT", @"features": @"S_FEATURES", @"pdf": @"MEDIA_TYPES", @"policy": @"LEVEL", @"lockdown": @"WEB_NATIVE_LOCKDOWN", @"fonts": @"WEB_NATIVE_LOCKDOWN"}[failure];
}

NSDictionary *HisnDict(id v) { return [v isKindOfClass:NSDictionary.class] ? v : nil; }
NSArray *HisnArray(id v) { return [v isKindOfClass:NSArray.class] ? v : @[]; }
NSString *HisnText(id v) { return [v isKindOfClass:NSString.class] && [v length] ? v : nil; }
NSInteger HisnInt(id v) { return [v isKindOfClass:NSNumber.class] ? [v integerValue] : 0; }

static NSArray<NSString *> *texts(NSArray *a) {
    return [a filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id v, id __unused b) { return HisnText(v) != nil; }]];
}

static HisnStatus parse(NSString *s) {
    NSUInteger i = [@[@"blocked", @"repaired", @"reduced", @"general", @"detect"] indexOfObject:s];
    return i == NSNotFound ? HisnStatusNone : (HisnStatus)i;
}

static NSInteger yearOf(NSString *cve) { return [cve hasPrefix:@"CVE-"] ? [cve substringFromIndex:4].integerValue : 0; }

@implementation HisnEntry {
    @package HisnStatus _at[HISN_LEVELS];
}
- (NSInteger)year { return yearOf(self.cveID); }
- (HisnStatus)statusAtLevel:(NSInteger)level { return level >= 1 && level <= HISN_LEVELS ? _at[level - 1] : HisnStatusNone; }
- (BOOL)isAddedByLevel:(NSInteger)level {
    HisnStatus here = [self statusAtLevel:level];
    return here <= HisnStatusReduced && here < [self statusAtLevel:level - 1]; // level 0: nothing
}
@end

static NSArray<NSString *> *causes(NSSet *mitigations) {
    NSMutableArray *out = [NSMutableArray array];
    if ([mitigations intersectsSet:[NSSet setWithObjects:@"WEB_JIT_OPT_OFF", @"WEB_JIT_OFF", @"WEB_WASM_OFF", nil]]) [out addObject:@"web.jit"];
    for (NSUInteger i = 0; i < HisnSwitchCount; i++) {
        NSArray *ids = [HisnSwitches[i].mitigations componentsSeparatedByString:@" "];
        if (ids && [mitigations intersectsSet:[NSSet setWithArray:ids]]) [out addObject:HisnSwitches[i].key];
    }
    return out;
}

@implementation HisnYear
@end

BOOL HisnExplains(HisnEntry *e, NSString *kind) {
    if ([kind isEqual:@"bug"]) return ![e.bug isEqual:@"unknown"]; // "Not Published" says it
    if ([kind isEqual:@"imp"]) return ![e.impact isEqual:@"Other"];
    // A part that Hisn has no words for, or one whose name already says what it does.
    return ![@[@"system", @"web_safari", @"web_downloads"] containsObject:e.part] &&
           ![@[@"Wi-Fi", @"Mail", @"Maps", @"Weather", @"Messages", @"Contacts", @"Calendar", @"Notes", @"Photos"] containsObject:e.component];
}

BOOL HisnShowsBug(HisnEntry *e) {
    if ([e.bug isEqual:@"dos"]) return ![e.impact isEqual:@"Crash / denial of service"];
    if ([e.bug isEqual:@"lock"]) return ![e.impact isEqual:@"Lock screen / physical access"];
    return e.bug.length > 0;
}

NSArray<HisnYear *> *HisnYears(NSArray<HisnEntry *> *entries) {
    NSMutableDictionary<NSNumber *, NSMutableArray *> *found = [NSMutableDictionary dictionary];
    for (HisnEntry *e in entries) {
        NSNumber *y = @(e.year < HISN_FIRST_YEAR ? 0 : e.year);
        if (!found[y]) found[y] = [NSMutableArray array];
        [found[y] addObject:e];
    }
    NSMutableArray *out = [NSMutableArray array];
    for (NSNumber *y in [found.allKeys sortedArrayUsingComparator:^(NSNumber *a, NSNumber *b) { return [b compare:a]; }]) {
        HisnYear *g = [HisnYear new];
        g.year = y.integerValue; g.entries = found[y];
        [out addObject:g];
    }
    return out;
}

static NSString *range(NSInteger first, NSInteger last) {
    return !last ? nil : first == last ? [NSString stringWithFormat:@"%ld", (long)last] : [NSString stringWithFormat:@"%ld–%ld", (long)first, (long)last];
}

NSString *HisnYearRange(NSArray<HisnYear *> *years) {
    NSInteger last = years.firstObject.year, first = last;
    for (HisnYear *y in years) if (y.year) first = y.year;
    return range(first, last);
}

@implementation HisnReport

+ (instancetype)reportWithDatabase:(id)root version:(NSString *)version policy:(NSDictionary *)policy installed:(HLib)installed {
    NSArray *cves = HisnDict(root)[@"cves"];
    if (!version || ![cves isKindOfClass:NSArray.class]) return nil;
    HisnReport *r = [self new];
    r.generated = HisnText(root[@"generated"]);
    NSString *newest = nil;
    for (id s in HisnArray(root[@"sources"])) {
        NSString *v = HisnText(HisnDict(s)[@"ver"]);
        if (v && (!newest || HVersionCompare(newest, v) == NSOrderedAscending)) newest = v;
    }
    r.tooOld = newest && HVersionCompare(newest, version) == NSOrderedAscending;

    NSSet *active = HActiveMitigations(policy, installed, version);
    NSDictionary *levels[HISN_LEVELS];
    NSSet *atLevel[HISN_LEVELS];
    HLib possible = HLibAll & ~(HLibFunctions & ~installed); // no level can turn off what WebKit's functions here do not allow
    for (int l = 0; l < HISN_LEVELS; l++) { levels[l] = HLevelDefaults(l + 1); atLevel[l] = HActiveMitigations(levels[l], possible, version); }
    NSMutableArray<HisnEntry *> *open = [NSMutableArray array];
    NSInteger first = NSIntegerMax, last = 0;
    for (NSDictionary *c in cves) @autoreleasepool {
        if (!HisnDict(c) || !HisnText(c[@"id"])) continue;
        r.total++;
        NSInteger year = yearOf(c[@"id"]);
        if (year >= HISN_FIRST_YEAR) { first = MIN(first, year); last = MAX(last, year); }
        HExposure exposure = r.tooOld ? HExposureUnknown : HExposureOf(c, version);
        if (exposure != HExposureOpen && exposure != HExposurePresumedOpen) continue;
        HisnEntry *e = [HisnEntry new];
        e.cveID = c[@"id"];
        e.component = HisnText(c[@"c"]) ?: @"";
        if (HisnText(c[@"aka"])) e.component = [NSString stringWithFormat:@"%@ (%@)", e.component, c[@"aka"]];
        e.impact = HisnText(c[@"imp"]) ?: @"";
        e.area = HisnText(c[@"surface"]) ?: @"";
        e.part = HisnText(c[@"part"]) ?: @"";
        e.bug = HisnText(c[@"bug"]) ?: @"";
        e.via = HisnText(c[@"via"]) ?: @"";
        e.exploited = HisnInt(c[@"exp"]) != 0;
        e.presumed = exposure == HExposurePresumedOpen;
        e.status = parse(HEffectiveStatus(c, policy, active));
        for (int l = 0; l < HISN_LEVELS; l++) e->_at[l] = parse(HEffectiveStatus(c, levels[l], atLevel[l]));
        NSMutableSet *m = [NSMutableSet setWithArray:HisnArray(c[@"m"])];
        [m intersectSet:active];
        e.causes = e.status <= HisnStatusReduced ? causes(m) : @[];
        e.campaigns = texts(HisnArray(c[@"camp"]));
        e.fixedIn = [[texts(HisnDict(c[@"fix"]).allValues) sortedArrayUsingComparator:^(id a, id b) { return HVersionCompare(a, b); }] componentsJoinedByString:@", "];
        [open addObject:e];
    }
    [open sortUsingComparator:^(HisnEntry *a, HisnEntry *b) {
        if (a.exploited != b.exploited) return a.exploited ? NSOrderedAscending : NSOrderedDescending;
        return [b.cveID compare:a.cveID options:NSNumericSearch];
    }];
    r.entries = open;
    r.years = range(first, last);
    return r;
}
@end

NSString *HisnLevelLine(NSString *key, NSString *version) {
    BOOL ios15 = HVersionCompare(version, @"16.0") == NSOrderedAscending;
    if ([key isEqual:@"LV1_GAIN_1"] && HVersionCompare(version, @"17.2") != NSOrderedAscending) return @"LV1_GAIN_1_17"; // only the check of the files is left
    if ([key isEqual:@"LV1_GAIN_2"] && (ios15 || HVersionCompare(version, @"17.0") != NSOrderedAscending)) return nil; // no switch, or iOS does it
    if ([key isEqual:@"LV1_COST_2"] && ios15) return nil;
    if ([key isEqual:@"LV4_COST_2"] && HVersionCompare(version, @"16.4") == NSOrderedAscending) return nil; // Lockdown Mode takes these away only from 16.4 on
    if (([key isEqual:@"LV2_GAIN_5"] || [key isEqual:@"LV2_COST_5"]) && !HAirDropCanAsk()) return nil;
    if ([key isEqual:@"LV2_GAIN_2"] && HVersionCompare(version, @"26.0") != NSOrderedAscending) return nil; // no switch for link pings
    if ([key isEqual:@"LV4_GAIN_OLD"] && !HisnSwitchHere(@"web.mathml", version)) return @"LV4_GAIN_OLD_15"; // MathML stays on before 15.4
    if ([key isEqual:@"LV4_COST_OLD"] && !HisnSwitchHere(@"web.mathml", version)) return nil;
    return key;
}
