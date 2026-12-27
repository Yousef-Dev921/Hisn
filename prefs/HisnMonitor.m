#import "HisnMonitor.h"
#import <sys/stat.h>
#import <sys/sysctl.h>
#import <unistd.h>

#define ETC @"/var/jb/etc/hisn"
#define SHARED_FOLDER @"/var/mobile/Library/Preferences/com.yousef.hisn"
enum { APPLY_TIME = 15, SETTLE_TIME = 3, RESULT_AGE = 600, MAX_JSON = 4 << 20 };

@implementation HisnApp
- (BOOL)needsAttention { return ![@[@"active", @"off", @"native_lockdown", @"not_started"] containsObject:self.result]; }
@end
@implementation HisnFinding
@end
@implementation HisnOldApp
@end

@implementation HisnVerify
- (NSUInteger)countWhere:(BOOL (^)(HisnApp *a))test {
    NSUInteger n = 0;
    for (HisnApp *a in self.apps) if (test(a)) n++;
    return n;
}
- (NSUInteger)openCount { return [self countWhere:^(HisnApp *a) { return (BOOL)![a.result isEqual:@"not_started"]; }]; }
- (NSUInteger)workingCount { return [self countWhere:^(HisnApp *a) { return (BOOL)(!a.needsAttention && ![a.result isEqual:@"not_started"]); }]; }
- (NSArray<NSString *> *)failedFixes {
    return [[self.fixes filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(HisnFix *f, id __unused b) { return f.failed || f.without; }]] valueForKey:@"key"];
}
- (BOOL)canRestart {
    for (HisnOldApp *a in self.oldApps) if (a.paused) return YES;
    return NO;
}
@end

static NSArray<NSString *> *plainLines(id list);

HisnVerify *HisnParseVerify(id json) {
    NSArray *rows = HisnDict(json)[@"processes"];
    if (![rows isKindOfClass:NSArray.class]) return nil;
    // An app or the web pages can have several processes: the row shows the worst result.
    NSArray *worstFirst = @[@"not_loaded", @"rwx", @"partial", @"outdated", @"unknown", @"rwx_unknown", @"native_lockdown", @"off", @"active", @"not_started"];
    NSMutableDictionary<NSString *, HisnApp *> *apps = [NSMutableDictionary dictionary];
    for (id r in rows) {
        NSString *process = HisnText(HisnDict(r)[@"process"]);
        if (!process || [HisnText(r[@"result"]) isEqual:@"hidden"]) continue; // the user cannot close that one
        BOOL web = [HisnText(r[@"kind"]) isEqual:@"web"] || [process hasPrefix:@"com.apple.WebKit.WebContent"];
        NSString *name = web ? @"web" : [HisnText(r[@"bundle"]) componentsSeparatedByString:@"."].lastObject ?: process;
        NSString *result = [worstFirst containsObject:HisnText(r[@"result"]) ?: @""] ? r[@"result"] : @"unknown"; // a newer version may know more
        HisnApp *a = apps[name];
        if (!a) {
            a = apps[name] = [HisnApp new];
            a.name = name; a.result = result; a.failures = [NSSet set];
        } else if ([worstFirst indexOfObject:result] < [worstFirst indexOfObject:a.result]) a.result = result;
        a.rejectedImages += MAX(0, HisnInt(r[@"rejected_images"]));
        NSMutableSet *f = [a.failures mutableCopy];
        for (id p in HisnArray(r[@"problems"])) if (HisnText(p) && HisnTitleKeyForFailure(p)) [f addObject:p]; // only names that we know
        if ([result isEqual:@"rwx"]) [f addObject:@"jit"];
        a.failures = f;
    }
    HisnVerify *v = [HisnVerify new];
    v.apps = [apps.allValues sortedArrayUsingComparator:^(HisnApp *a, HisnApp *b) {
        BOOL x = [a.name isEqual:@"web"], y = [b.name isEqual:@"web"];
        return x != y ? (x ? NSOrderedAscending : NSOrderedDescending) : [a.name caseInsensitiveCompare:b.name];
    }];
    NSMutableArray *fixes = [NSMutableArray array];
    for (id d in HisnArray(json[@"fixes"])) {
        if (![HisnFixKeys() containsObject:HisnText(HisnDict(d)[@"key"]) ?: @""]) continue; // a newer version may know more
        HisnFix *f = [HisnFix new];
        f.key = d[@"key"];
        f.on = HisnInt(d[@"on"]) != 0;
        f.covered = MAX(0, HisnInt(d[@"covered"])); f.failed = MAX(0, HisnInt(d[@"failed"]));
        f.old = MAX(0, HisnInt(d[@"old"])); f.refused = MAX(0, HisnInt(d[@"refused"])); f.without = MAX(0, HisnInt(d[@"without"]));
        [fixes addObject:f];
    }
    v.fixes = fixes;
    v.notApplied = json[@"applied"] && !HisnInt(json[@"applied"]);
    NSMutableArray *names = [NSMutableArray array];
    for (id n in HisnArray(json[@"fix_not_covered"])) if (HisnText(n) && ![names containsObject:n]) [names addObject:n];
    v.withoutFixes = names;
    NSMutableArray *services = [NSMutableArray array];
    for (id n in HisnArray(json[@"reboot_for"])) if (HisnText(n)) [services addObject:n];
    v.rebootFor = services;
    NSMutableArray *old = [NSMutableArray array];
    for (id d in HisnArray(json[@"old_apps"])) {
        if (!HisnText(HisnDict(d)[@"name"])) continue;
        HisnOldApp *a = [HisnOldApp new];
        a.title = d[@"name"]; a.bundle = HisnText(d[@"bundle"]) ?: @""; a.paused = HisnInt(d[@"paused"]) != 0;
        [old addObject:a];
    }
    v.oldApps = old;
    v.report = plainLines(json[@"report"]);
    return v;
}

// Only short lines of plain characters, so that a page and a public post show exactly what is there.
static NSArray<NSString *> *plainLines(id list) {
    static NSRegularExpression *plain;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ plain = [NSRegularExpression regularExpressionWithPattern:@"^[A-Za-z0-9][A-Za-z0-9 ._,=/+-]{0,1999}$" options:0 error:NULL]; });
    NSMutableArray *out = [NSMutableArray array];
    for (id l in HisnArray(list)) if (HisnText(l) && [plain firstMatchInString:l options:0 range:NSMakeRange(0, [l length])] && out.count < 40) [out addObject:l];
    return out;
}

NSArray<NSString *> *HisnProbeLines(id json) {
    NSData *d = [HisnText(json) dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *a = d ? HisnDict([NSJSONSerialization JSONObjectWithData:d options:0 error:NULL]) : nil;
    if (!HisnArray(a[@"on"]).count && !HisnArray(a[@"off"]).count) return nil;
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *k in @[@"on", @"off", @"odd"]) {
        NSMutableArray *names = [NSMutableArray array];
        for (id n in HisnArray(a[k])) if (HisnText(n) && [n length] < 30) [names addObject:n];
        [out addObject:[NSString stringWithFormat:@"web-%@ %@", k, names.count ? [names componentsJoinedByString:@" "] : @"none"]];
    }
    return plainLines(out);
}

@implementation HisnFix
@end

@implementation HisnSafety
- (NSUInteger)reviewCount { return self.findings.count + self.accessRisks.count + (self.fixableFiles > 0) + (self.manualFiles > 0); }
@end

static NSArray<HisnFinding *> *findings(id list, NSString *kindKey, NSString *subjectKey) {
    NSMutableArray *out = [NSMutableArray array];
    for (id d in HisnArray(list)) {
        if (!HisnDict(d)) continue;
        HisnFinding *f = [HisnFinding new];
        f.kind = HisnText(d[kindKey]) ?: @"other";
        f.subject = HisnText(d[subjectKey]);
        [out addObject:f];
    }
    return out;
}

HisnSafety *HisnParseSafety(id scanJSON, id hardenJSON) {
    NSDictionary *scan = HisnDict(scanJSON), *harden = HisnDict(hardenJSON);
    if (!scan && !harden) return nil;
    HisnSafety *s = [HisnSafety new];
    NSDictionary *device = HisnDict(scan[@"device"]), *shutdown = HisnDict(device[@"shutdown_log"]), *checks = HisnDict(scan[@"checks"]);
    s.hasScan = [scan[@"findings"] isKindOfClass:NSArray.class] && checks;
    s.paths = HisnInt(checks[@"paths"]); s.hashes = HisnInt(checks[@"hashes"]);
    NSMutableArray *found = [findings(scan[@"findings"], @"kind", @"subject") mutableCopy];
    for (id p in HisnArray(shutdown[@"suspicious"])) {
        if (!HisnText(p)) continue;
        HisnFinding *f = [HisnFinding new];
        f.kind = @"shutdown"; f.subject = p;
        [found addObject:f];
    }
    s.findings = found;
    s.shutdownChecked = HisnInt(shutdown[@"checked"]) != 0;
    s.shutdownEntries = HisnInt(shutdown[@"entries"]);
    s.profiles = findings(device[@"profiles"], @"kind", @"name");
    s.notes = findings(scan[@"note_items"], @"code", @"subject");
    // When the profiles could not be read, hisnctl sends an empty list and says so in a note.
    s.hasProfiles = [device[@"profiles"] isKindOfClass:NSArray.class] && ![[s.notes valueForKey:@"kind"] containsObject:@"profiles_unreadable"];
    NSDictionary *summary = HisnDict(harden[@"summary"]);
    s.hasHarden = summary && [harden[@"access_risks"] isKindOfClass:NSArray.class];
    s.fixableFiles = HisnInt(summary[@"fixable"]); s.manualFiles = HisnInt(summary[@"manual"]);
    NSMutableArray *risks = [NSMutableArray array];
    for (id r in HisnArray(harden[@"access_risks"])) if (HisnText(HisnDict(r)[@"id"])) [risks addObject:r[@"id"]];
    s.accessRisks = risks;
    return s;
}

// The request that is being answered.
@interface HisnRequest : NSObject
@property (nonatomic, copy) NSString *run, *identifier;
@property (nonatomic) NSTimeInterval sent;
@property (nonatomic) BOOL answered; // the service has started on it
@end
@implementation HisnRequest
@end

@implementation HisnMonitor {
    NSString *_root, *_signature;
    NSTimeInterval (^_clock)(void);
    NSTimeInterval _verifiedPolicy, _verifiedAt, _triedPolicy;
    HisnRequest *_request;
    NSMutableArray<NSString *> *_queue;
    NSMutableDictionary<NSString *, NSString *> *_errors;
    HisnVerify *_lastVerify;
    HSupport *_support;
}

static NSString *sysctlText(const char *name) {
    char b[64]; size_t n = sizeof b;
    return sysctlbyname(name, b, &n, NULL, 0) ? nil : HisnText(@(b));
}

+ (instancetype)shared {
    static HisnMonitor *m;
    static dispatch_once_t once;
    // The kernel's answer; other tweaks can change what UIDevice says.
    dispatch_once(&once, ^{ m = [[self alloc] initWithRoot:@"" version:sysctlText("kern.osproductversion") ?: @"0" clock:^{ return NSDate.date.timeIntervalSince1970; }]; });
    return m;
}

- (instancetype)initWithRoot:(NSString *)root version:(NSString *)version clock:(NSTimeInterval (^)(void))clock {
    if ((self = [super init])) {
        _root = [root copy];
        _version = [version copy];
        _model = sysctlText("hw.machine") ?: @"";
        _build = sysctlText("kern.osversion") ?: @"";
        _clock = [clock copy];
        _store = [[HisnStore alloc] initWithPath:[self path:SHARED_FOLDER @".plist"]];
        _queue = [NSMutableArray array];
        _errors = [NSMutableDictionary dictionary];
        _verifiedPolicy = _triedPolicy = -1;
        NSDictionary *old = [self resultFor:@"safety"];
        if ([old[@"state"] isEqual:@"done"]) [self takeSafety:old];
        [self refresh];
    }
    return self;
}

static NSString *const DEVICES = @"/var/jb/usr/share/hisn/devices.json";
- (HSupport *)support {
    if (!_support) _support = HSupportOf([self json:DEVICES], _version, _build, _model, HProcessor(), @HISN_VERSION);
    return _support;
}
- (BOOL)confirmed { return self.support.confirmed; }
- (HChip)chip { return HChipOf(_model, HProcessor()); }
- (NSArray<NSString *> *)confirmedFor:(HChip)chip { return HSupportConfirmed([self json:DEVICES], chip, @HISN_VERSION); }
- (NSArray<NSString *> *)problemsFor:(HChip)chip { return HSupportProblems([self json:DEVICES], chip, @HISN_VERSION); }
- (BOOL)otherJailbreak { return ![NSFileManager.defaultManager fileExistsAtPath:[self path:@"/var/jb/basebin/.version"]]; } // Dopamine writes it

- (BOOL)hasLockdownMode { return HHasLockdown(_version); }

- (NSInteger)daysSinceRestart {
    struct timeval boot; size_t n = sizeof boot;
    if (sysctlbyname("kern.boottime", &boot, &n, NULL, 0) || boot.tv_sec <= 0) return 0;
    return MAX(0, (NSInteger)((_clock() - boot.tv_sec) / 86400));
}

- (NSString *)path:(NSString *)p { return [_root stringByAppendingString:p]; }

- (BOOL)exists:(NSString *)p {
    struct stat st;
    return lstat([self path:p].fileSystemRepresentation, &st) == 0;
}

- (NSTimeInterval)changed:(NSString *)p { // 0 when missing
    struct stat st;
    return stat([self path:p].fileSystemRepresentation, &st) ? 0 : (NSTimeInterval)st.st_mtimespec.tv_sec + st.st_mtimespec.tv_nsec / 1e9;
}

- (NSData *)read:(NSString *)p max:(off_t)max {
    struct stat st;
    NSString *full = [self path:p];
    if (stat(full.fileSystemRepresentation, &st) || !S_ISREG(st.st_mode) || st.st_size > max) return nil;
    return [NSData dataWithContentsOfFile:full];
}

- (id)json:(NSString *)p {
    NSData *d = [self read:p max:MAX_JSON];
    return d ? [NSJSONSerialization JSONObjectWithData:d options:0 error:NULL] : nil;
}

- (id)database { return [self json:@"/var/jb/usr/share/hisn/hisn-db.json"]; }

// nil when missing, damaged or of another form than this version knows.
- (NSDictionary *)resultFor:(NSString *)run {
    NSDictionary *r = HisnDict([self json:[NSString stringWithFormat:SHARED_FOLDER @".result-%@.json", run]]);
    return HisnInt(r[@"schema"]) == 1 && HisnText(r[@"id"]) && HisnText(r[@"state"]) ? r : nil;
}

- (NSDate *)finishedIn:(NSDictionary *)result {
    NSInteger t = HisnInt(result[@"finished"]);
    return [NSDate dateWithTimeIntervalSince1970:t > 0 ? t : _clock()];
}

- (void)takeSafety:(NSDictionary *)result {
    HisnSafety *s = HisnParseSafety(result[@"scan"], result[@"harden"]);
    if (!s) { _errors[@"safety"] = @"SC_FAILED"; return; }
    s.finished = [self finishedIn:result];
    _safety = s;
}

#pragma mark Requests

// One at a time, because there is one request file.
- (void)check:(NSString *)run {
    if ([self isChecking:run]) return;
    [_errors removeObjectForKey:run];
    [_queue addObject:run];
    [self refresh];
}

- (void)checkAgain:(NSString *)run {
    if (![_request.run isEqual:run]) { [self check:run]; return; }
    if (![_queue containsObject:run]) [_queue insertObject:run atIndex:0];
}

- (BOOL)isChecking:(NSString *)run { return [_request.run isEqual:run] || [_queue containsObject:run]; }
- (NSString *)errorFor:(NSString *)run { return _errors[run]; }

- (void)finish:(NSString *)error {
    if (error) _errors[_request.run] = error;
    else if ([_request.run isEqual:@"enable"]) [_errors removeObjectForKey:@"enable"];
    else [_errors removeObjectsForKeys:@[@"verify", @"restart"]]; // both end with a new look at the open apps
    _request = nil;
}

- (void)advance {
    if (_request) {
        NSTimeInterval waited = _clock() - _request.sent;
        if ([_request.run isEqual:@"enable"]) {
            if (![self exists:ETC @"/disabled"]) [self finish:nil];
            else if (waited > 20 || waited < 0) [self finish:@"SC_NOSERVICE"];
        } else {
            BOOL verify = ![_request.run isEqual:@"safety"];
            NSDictionary *r = [self resultFor:_request.run];
            if ([r[@"id"] isEqual:_request.identifier]) _request.answered = YES; else r = nil;
            if ([r[@"state"] isEqual:@"done"]) {
                if (verify) {
                    _lastVerify = HisnParseVerify(r[@"verify"]);
                    _lastVerify.finished = [self finishedIn:r];
                    _verifiedAt = _clock();
                    _verifiedPolicy = _triedPolicy;
                    [self finish:_lastVerify ? nil : @"SC_FAILED"];
                } else {
                    [self takeSafety:r];
                    _request = nil;
                }
            } else if (r && ![r[@"state"] isEqual:@"running"]) [self finish:@"SC_FAILED"];
            else if (!_request.answered && (waited > 10 || waited < 0)) [self finish:@"SC_NOSERVICE"];
            else if (waited > (verify ? 20 : 90) || waited < 0) [self finish:@"SC_FAILED"];
        }
    }
    if (_request || !_queue.count) return;
    _request = [HisnRequest new];
    _request.run = _queue.firstObject;
    _request.identifier = NSUUID.UUID.UUIDString;
    _request.sent = _clock();
    [_queue removeObjectAtIndex:0];
    if (![_request.run isEqual:@"safety"]) _triedPolicy = [self changed:ETC @"/policy.conf"];
    if (!HisnWritePlist([self path:SHARED_FOLDER @".request.plist"], @{@"id": _request.identifier, @"run": _request.run}, 0600)) [self finish:@"SC_FAILED"];
}

#pragma mark State

- (HisnVerify *)verify {
    BOOL current = _verifiedPolicy == [self changed:ETC @"/policy.conf"] && fabs(_clock() - _verifiedAt) < RESULT_AGE;
    // "Not applied" is not final while the settings are being applied, and the policy file may stay as it is.
    NSTimeInterval since = _verifiedAt - [self changed:SHARED_FOLDER @".plist"];
    if (_lastVerify.notApplied && since < SETTLE_TIME && since > -RESULT_AGE) current = NO;
    return current ? _lastVerify : nil;
}

- (BOOL)library:(NSString *)name {
    return [self exists:[@"/var/jb/usr/lib/TweakInject/" stringByAppendingString:name]] || [self exists:[@"/var/jb/Library/MobileSubstrate/DynamicLibraries/" stringByAppendingString:name]];
}

- (HisnState)readState {
    NSMutableArray *missing = [NSMutableArray array];
    NSDictionary *libraries = @{@"HisnWeb.dylib": @(HLibWeb), @"HisnMedia.dylib": @(HLibMedia), @"HisnFix.dylib": @(HLibFix)};
    _installed = 0;
    for (NSString *l in @[@"HisnWeb.dylib", @"HisnMedia.dylib", @"HisnFix.dylib"]) {
        NSString *filter = [l.stringByDeletingPathExtension stringByAppendingString:@".plist"]; // without it nothing loads the library
        if (![self library:l]) [missing addObject:l];
        else if (![self library:filter]) [missing addObject:filter];
        else _installed |= [libraries[l] unsignedIntegerValue];
    }
    _installed |= HFunctionsIn([self read:ETC @"/symbols.conf" max:HISN_SYMS_MAX], _version) | (self.verify.notApplied ? 0 : HAirDropCanAsk() ? HLibSettings : HLibSettings & ~HLibAirDrop);
    for (NSString *f in @[@"/var/jb/usr/bin/hisnctl", @"/var/jb/usr/share/hisn/hisn-db.json"]) if (![self exists:f]) [missing addObject:f.lastPathComponent];
    _missing = missing;

    struct stat st; // the libraries take no file that others can change
    BOOL own = !stat([self path:ETC @"/policy.conf"].fileSystemRepresentation, &st) && st.st_uid == (_root.length ? getuid() : 0) && !(st.st_mode & 022); // a test has a root folder of its own
    NSData *file = own ? [self read:ETC @"/policy.conf" max:8192] : nil;
    NSDictionary *used = HParsePolicy(file);
    _store.used = used;
    NSMutableDictionary *p = [used ?: HLevelDefaults(1) mutableCopy]; // the libraries do the same without a usable file
    BOOL safe = [self exists:@"/var/jb/basebin/.safe_mode"] || [self exists:@"/var/mobile/.eksafemode"], killed = [self exists:ETC @"/disabled"];
    if (safe || killed) p[@"enabled"] = @"0";
    _policy = p;

    if (missing.count) return HisnStateMissing;
    if (safe) return HisnStateSafeMode;
    if (killed) {
        NSData *why = [self read:ETC @"/disabled" max:1024];
        NSString *text = why ? [[NSString alloc] initWithData:why encoding:NSUTF8StringEncoding] : nil;
        return [text hasPrefix:@"automatic:"] ? HisnStateStoppedItself : HisnStateKilled;
    }
    if (![_store.policy isEqual:used])
        return fabs(_clock() - [self changed:SHARED_FOLDER @".plist"]) < APPLY_TIME ? HisnStateApplying : HisnStateNotApplied;
    if (![used[@"enabled"] isEqual:@"1"]) return HisnStateOff;

    HisnVerify *v = self.verify;
    if (v.notApplied) return HisnStateNotApplied;
    if (!v) return _errors[@"verify"] && _triedPolicy == [self changed:ETC @"/policy.conf"] ? HisnStateCheckFailed : HisnStateChecking;
    NSMutableSet *results = [NSMutableSet set];
    for (HisnApp *a in v.apps) [results addObject:a.result];
    // First what the user can solve in one step, then the rest.
    if (v.rebootFor.count) return HisnStateReboot;
    if ([results containsObject:@"outdated"] || v.oldApps.count) return HisnStateReopen;
    if ([results containsObject:@"not_loaded"]) return HisnStateNotLoaded;
    if ([results containsObject:@"partial"] || [results containsObject:@"rwx"] || v.failedFixes.count) return HisnStateUnsupported;
    if ([results containsObject:@"unknown"] || [results containsObject:@"rwx_unknown"]) return HisnStateCheckFailed;
    return v.openCount ? HisnStateWorking : HisnStateNothingOpen;
}

- (BOOL)running { return [_policy[@"enabled"] isEqual:@"1"] && (_installed & HLibFiles); }

- (void)refresh {
    [self advance];
    _state = [self readState];
    // Settings that were just applied deserve a new check without being asked.
    if (_state == HisnStateChecking && ![self isChecking:@"verify"]) {
        [_queue addObject:@"verify"];
        [self advance];
    }
    NSString *now = [NSString stringWithFormat:@"%ld|%lu|%@|%@|%@|%@|%@|%f|%@|%@", (long)_state, (unsigned long)_installed, _missing, _policy, _store.policy, _errors, _request.run, _verifiedAt, _safety.finished, _queue];
    if ([now isEqual:_signature]) return;
    _signature = now;
    _changes++;
}

#pragma mark Report

- (NSString *)reportWith:(NSArray<NSString *> *)web {
    NSArray *lines = self.verify.report;
    return lines.count ? [[[lines arrayByAddingObjectsFromArray:web ?: @[]] arrayByAddingObject:H_REPORT_END] componentsJoinedByString:@"\n"] : nil;
}
@end
