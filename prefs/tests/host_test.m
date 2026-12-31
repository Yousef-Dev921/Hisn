// Host (macOS) test: a temporary folder stands for "/", so nothing outside it is read or written.
#import "HisnMonitor.h"
#import "HisnSetup.h"
#import "HisnIcons.h"
#include <sys/stat.h>
#include <sys/time.h>

static int failures, checks;
#define CHECK(c) do { checks++; if (!(c)) { failures++; printf("FAIL line %d: %s\n", __LINE__, #c); } } while (0)

static NSString *root;
static NSTimeInterval now;
static NSString *const PREFS = @"/var/mobile/Library/Preferences/com.yousef.hisn";
static NSString *at(NSString *p) { return [root stringByAppendingString:p]; }

static void put(NSString *p, id content) {
    NSData *d = [content isKindOfClass:NSData.class] ? content : [content isKindOfClass:NSString.class] ? [content dataUsingEncoding:NSUTF8StringEncoding] : [NSJSONSerialization dataWithJSONObject:content options:0 error:NULL];
    [NSFileManager.defaultManager createDirectoryAtPath:at(p).stringByDeletingLastPathComponent withIntermediateDirectories:YES attributes:nil error:NULL];
    if (![d writeToFile:at(p) atomically:YES]) CHECK(!"write");
}
static void cut(NSString *p) { [NSFileManager.defaultManager removeItemAtPath:at(p) error:NULL]; }
static void stamp(NSString *p, NSTimeInterval t) { struct timeval v[2] = {{(time_t)t, 0}, {(time_t)t, 0}}; utimes(at(p).fileSystemRepresentation, v); }

static NSDictionary *request(void) { return [NSDictionary dictionaryWithContentsOfFile:at([PREFS stringByAppendingString:@".request.plist"])]; }
static void answer(NSString *run, NSDictionary *more) {
    NSMutableDictionary *r = [@{@"schema": @1, @"id": request()[@"id"] ?: @"", @"run": run, @"state": @"done", @"error": @"", @"finished": @((long)now)} mutableCopy];
    [r addEntriesFromDictionary:more];
    put([PREFS stringByAppendingFormat:@".result-%@.json", run], r);
}
static NSDictionary *row(NSString *process, NSString *bundle, NSString *result, NSArray *problems) {
    return @{@"pid": @1, @"process": process, @"bundle": bundle, @"result": result, @"rejected_images": @2, @"problems": problems};
}

static NSString *symbols(void) { // like symbols.conf: a line for every WebKit function
    NSString *c = [NSString stringWithContentsOfFile:@"../shared/hisn_symcache.c" encoding:NSUTF8StringEncoding error:NULL];
    NSMutableString *out = [NSMutableString stringWithString:@"dsc=X n=18\n"];
    for (NSString *part in [c componentsSeparatedByString:@"\""]) if ([part hasPrefix:@"__ZN"]) [out appendFormat:@"1f0 %@\n", part];
    [out appendString:@"0 backup.files\n0 backup.restore\n"];
    return out;
}

static HisnMonitor *installed(void) { // a complete installation at level 1, nothing checked yet
    cut(@"");
    for (NSString *f in @[@"/var/jb/usr/bin/hisnctl", @"/var/jb/usr/share/hisn/hisn-db.json", @"/var/jb/usr/lib/TweakInject/HisnWeb.dylib",
                          @"/var/jb/usr/lib/TweakInject/HisnMedia.dylib", @"/var/jb/usr/lib/TweakInject/HisnFix.dylib",
                          @"/var/jb/usr/lib/TweakInject/HisnWeb.plist", @"/var/jb/usr/lib/TweakInject/HisnMedia.plist", @"/var/jb/usr/lib/TweakInject/HisnFix.plist"]) put(f, @"x");
    put(@"/var/jb/etc/hisn/symbols.conf", symbols());
    put(@"/var/jb/etc/hisn/policy.conf", HSerializePolicy(HLevelDefaults(1)));
    put([PREFS stringByAppendingString:@".other"], @"x");
    now = 1766600000;
    HisnMonitor *m = [[HisnMonitor alloc] initWithRoot:root version:@"16.5" clock:^{ return now; }];
    return m;
}

static HisnState after(HisnMonitor *m, NSArray *rows, NSDictionary *net) { // state after a check with this result
    now += 60;
    if (![m isChecking:@"verify"]) [m check:@"verify"];
    answer(@"verify", @{@"verify": [net isKindOfClass:NSDictionary.class] ? @{@"processes": rows, @"fixes": net[@"fixes"] ?: @[], @"fix_not_covered": net[@"without"] ?: @[], @"reboot_for": net[@"reboot"] ?: @[]} : @{@"processes": rows, @"fixes": (id)net ?: @7, @"fix_not_covered": @{}}});
    [m refresh];
    return m.state;
}

static void testVersionsAndReport(void) {
    NSDictionary *jit = @{@"id": @"CVE-2023-2", @"c": @"WebKit", @"fix": @{@"16": @"16.6", @"15": @"15.7.7"}, @"imp": @"Code execution", @"exp": @YES, @"camp": @[@"coruna", @5],
        @"surface": @"web", @"m": @[@"WEB_JIT_OPT_OFF", @"WEB_JIT_OFF"], @"s": @{@"1": @"reduced", @"2": @"reduced", @"3": @"blocked", @"4": @"blocked"}};
    NSDictionary *webp = @{@"id": @"CVE-2023-9", @"c": @"ImageIO", @"fix": @{@"16": @"16.6"}, @"m": @[@"IMG_VERIFY_WEBP"], @"s": @{@"1": @"blocked", @"2": @"blocked", @"3": @"blocked", @"4": @"blocked"}};
    NSDictionary *gl = @{@"id": @"CVE-2023-10", @"c": @"ANGLE", @"fix": @{@"17": @"17.1"}, @"m": @[@"WEB_WEBGL_OFF"], @"s": @{@"1": @"none", @"2": @"blocked", @"3": @"blocked", @"4": @"blocked"}};
    NSDictionary *db = @{@"generated": @"2026-12-24", @"sources": @[@{@"ver": @"27.3.1"}, @{@"ver": @5}, @"x"], @"cves": @[
        @{@"id": @"CVE-2024-10", @"c": @"Kernel", @"fix": @{@"17": @"17.4"}, @"s": @{@"1": @"none"}}, jit, webp, gl, @{@"id": @"CVE-2022-1", @"fix": @{@"16": @"16.1"}},
        @{@"id": @"CVE-2022-2", @"fix": @{}}, @{@"id": @"CVE-2022-3", @"fix": @"x", @"m": @7, @"s": @[]}, @"junk", @{@"id": @7}]};
    HisnReport *(^report)(NSDictionary *, HLib) = ^(NSDictionary *policy, HLib libs) { return [HisnReport reportWithDatabase:db version:@"16.5" policy:policy installed:libs]; };
    HisnEntry *(^find)(HisnReport *, NSString *) = ^(HisnReport *r, NSString *identifier) {
        for (HisnEntry *e in r.entries) if ([e.cveID isEqual:identifier]) return e;
        return (HisnEntry *)nil;
    };
    HisnReport *r = report(HLevelDefaults(1), HLibAll);
    CHECK(r.total == 7 && r.entries.count == 4 && [r.generated isEqual:@"2026-12-24"] && !r.tooOld);
    CHECK([r.entries[0].cveID isEqual:@"CVE-2023-2"] && [r.entries[1].cveID isEqual:@"CVE-2024-10"] && [r.entries[2].cveID isEqual:@"CVE-2023-10"]); // 10 is newer than 9
    HisnEntry *e = find(r, @"CVE-2023-2");
    CHECK(e.status == HisnStatusReduced && e.exploited && !e.presumed && [e.causes isEqual:@[@"web.jit"]] && [e.campaigns isEqual:@[@"coruna"]] && [e.fixedIn isEqual:@"15.7.7, 16.6"]);
    CHECK([e statusAtLevel:1] == HisnStatusReduced && [e statusAtLevel:2] == HisnStatusReduced && [e statusAtLevel:3] == HisnStatusBlocked && [e statusAtLevel:0] == HisnStatusNone && [e statusAtLevel:HISN_LEVELS + 1] == HisnStatusNone);
    CHECK([e isAddedByLevel:1] && ![e isAddedByLevel:2] && [e isAddedByLevel:3] && ![e isAddedByLevel:4]);
    e = find(r, @"CVE-2023-10");
    CHECK(e.presumed && e.status == HisnStatusNone && !e.causes.count && ![e isAddedByLevel:1] && [e isAddedByLevel:2] && ![e isAddedByLevel:3]);
    // A single stricter setting counts for the device, not for the plain levels.
    NSDictionary *custom = HBuildPolicy(@{@"web_webgl": @NO}, 0, [NSMutableArray array]);
    e = find(report(custom, HLibAll), @"CVE-2023-10");
    CHECK(e.status == HisnStatusBlocked && [e.causes isEqual:@[@"web.webgl"]] && [e statusAtLevel:1] == HisnStatusNone);
    // Patched ranks between blocked and mitigated, and the search also finds common names.
    NSDictionary *fix = @{@"cves": @[@{@"id": @"CVE-2026-1", @"c": @"boringssl", @"aka": @"AirDrop", @"fix": @{@"17": @"17.7"}, @"m": @[@"NET_TLS_LEAF"], @"s": @{@"1": @"repaired", @"2": @"repaired", @"3": @"repaired", @"4": @"repaired"}}]};
    e = [HisnReport reportWithDatabase:fix version:@"16.5" policy:HLevelDefaults(1) installed:HLibAll].entries[0];
    CHECK(e.status == HisnStatusRepaired && [e.component isEqual:@"boringssl (AirDrop)"] && [e.causes isEqual:@[@"net.tls_leaf"]] && [e isAddedByLevel:1] && ![e isAddedByLevel:2]);
    CHECK(HisnStatusBlocked < HisnStatusRepaired && HisnStatusRepaired < HisnStatusReduced);
    CHECK(HisnStatusReduced < HisnStatusGeneral && HisnStatusGeneral < HisnStatusDetect);
    // General hardening is shown under its own name and never counts as covered.
    NSDictionary *hard = @{@"cves": @[@{@"id": @"CVE-2026-2", @"fix": @{@"17": @"17.7"}, @"m": @[@"WEB_JIT_OFF"], @"s": @{@"1": @"none", @"2": @"none", @"3": @"general", @"4": @"general"}}]};
    e = [HisnReport reportWithDatabase:hard version:@"16.5" policy:HLevelDefaults(3) installed:HLibAll].entries[0];
    CHECK(e.status == HisnStatusGeneral && !e.causes.count && [e statusAtLevel:2] == HisnStatusNone && [e statusAtLevel:3] == HisnStatusGeneral);
    CHECK(![e isAddedByLevel:3] && ![e isAddedByLevel:4]);
    // Without a library, or while nothing runs, nothing is closed.
    CHECK(find(report(HLevelDefaults(2), HLibAll & ~HLibMedia), @"CVE-2023-9").status == HisnStatusNone);
    CHECK(find(report(HLevelDefaults(3), HLibAll & ~HLibMedia), @"CVE-2023-2").status == HisnStatusBlocked);
    // Where WebKit's functions are missing, no level closes it either.
    e = find(report(HLevelDefaults(2), HLibAll & ~HLibWebGL), @"CVE-2023-10");
    CHECK(e.status == HisnStatusNone && !e.causes.count && [e statusAtLevel:2] == HisnStatusNone && [e statusAtLevel:3] == HisnStatusNone);
    CHECK([find(report(HLevelDefaults(2), HLibAll & ~HLibWebGL), @"CVE-2023-2") statusAtLevel:3] == HisnStatusBlocked);
    NSDictionary *native = @{@"cves": @[@{@"id": @"CVE-2024-1", @"fix": @{@"17": @"17.1"}, @"m": @[@"WEB_LDM_NATIVE"], @"s": @{@"1": @"none", @"2": @"none", @"3": @"none", @"4": @"reduced"}}]};
    CHECK([[HisnReport reportWithDatabase:native version:@"16.0" policy:HLevelDefaults(4) installed:HLibAll].entries[0] statusAtLevel:4] == HisnStatusReduced);
    e = [HisnReport reportWithDatabase:native version:@"15.8" policy:HLevelDefaults(4) installed:HLibAll].entries[0]; // no Lockdown Mode there
    CHECK(e.status == HisnStatusNone && [e statusAtLevel:4] == HisnStatusNone);
    NSMutableDictionary *off = [HLevelDefaults(3) mutableCopy];
    off[@"enabled"] = @"0";
    for (HisnEntry *x in report(off, HLibAll).entries) CHECK(x.status == HisnStatusNone && !x.causes.count);
    r = [HisnReport reportWithDatabase:db version:@"27.4" policy:HLevelDefaults(1) installed:HLibAll];
    CHECK(r.tooOld && !r.entries.count);
    for (id junk in @[@[], @{}, @{@"cves": @{}}, @5, NSNull.null]) CHECK(![HisnReport reportWithDatabase:junk version:@"16.5" policy:HLevelDefaults(1) installed:HLibAll]);
}

static void testStore(void) {
    cut(@"");
    put([PREFS stringByAppendingString:@".other"], @"x");
    HisnStore *st = [[HisnStore alloc] initWithPath:at([PREFS stringByAppendingString:@".plist"])];
    CHECK(!st.settings.count && [st.policy isEqual:HLevelDefaults(1)] && !st.changedKeys.count);
    CHECK([st setValue:@"0" forKey:@"web.webgl"] && [st.changedKeys isEqual:@[@"web.webgl"]] && [st.settings[@"web_webgl"] isEqual:@NO]);
    CHECK([st setValue:@"1" forKey:@"web.webgl"] && !st.changedKeys.count && !st.settings[@"web_webgl"]);
    CHECK([st setValue:@"off" forKey:@"web.jit"] && [st setEnabled:NO] && [st.policy[@"web.jit"] isEqual:@"off"]);
    CHECK([st restoreLevelValues] && !st.changedKeys.count && [st.policy[@"enabled"] isEqual:@"0"]);
    CHECK([st setValue:@"full" forKey:@"web.jit"] && [st setLevel:2] && st.level == 2 && !st.changedKeys.count);
    NSDictionary *same = st.settings;
    CHECK([st rewrite] && [st.settings isEqual:same]);
    struct stat s;
    CHECK(!stat(st.path.fileSystemRepresentation, &s) && (s.st_mode & 0777) == 0644);
    CHECK([[NSFileManager.defaultManager contentsOfDirectoryAtPath:st.path.stringByDeletingLastPathComponent error:nil] count] == 2); // no temporary files
    put([PREFS stringByAppendingString:@".plist"], @"not a plist");
    CHECK(!st.settings.count && st.level == 1);
    CHECK(![[[HisnStore alloc] initWithPath:@"/nonexistent/x.plist"] setLevel:1]);
}

static void testStates(void) {
    HisnMonitor *m = installed();
    CHECK(m.installed == HLibAll && m.hasLockdownMode);
    // Lowest first; every step adds a reason that must win over the ones before.
    CHECK(m.state == HisnStateChecking && [m isChecking:@"verify"] && [request()[@"run"] isEqual:@"verify"] && [request()[@"id"] length] == 36);
    CHECK(after(m, @[], nil) == HisnStateNothingOpen);
    CHECK(after(m, @[row(@"WhatsApp", @"net.whatsapp.WhatsApp", @"not_started", @[])], nil) == HisnStateNothingOpen && !m.verify.openCount);
    CHECK(after(m, @[row(@"com.apple.WebKit.WebContent", @"", @"active", @[])], @{@"without": @[@"a", @"a", @3],
        @"fixes": @[@{@"key": @"net.tls_leaf", @"on": @YES, @"covered": @40, @"waiting": @2, @"failed": @0, @"old": @-5, @"refused": @"x"}, @{@"key": @"from.the_future", @"failed": @1}, @7]}) == HisnStateWorking);
    CHECK(m.verify.fixes.count == 1 && m.verify.fixes[0].on && m.verify.fixes[0].covered == 40 &&!m.verify.fixes[0].old && !m.verify.fixes[0].refused && !m.verify.failedFixes.count && [m.verify.withoutFixes isEqual:@[@"a"]]);
    CHECK(after(m, @[row(@"x", @"net.whatsapp.WhatsApp", @"active", @[])], @{@"fixes": @[@{@"key": @"lock.usb", @"on": @YES, @"failed": @1}]}) == HisnStateUnsupported && [m.verify.failedFixes isEqual:@[@"lock.usb"]]);
    CHECK(after(m, @[row(@"x", @"net.whatsapp.WhatsApp", @"active", @[])], @{@"fixes": @[@{@"key": @"msg.resend", @"on": @YES, @"without": @1}]}) == HisnStateUnsupported && [m.verify.failedFixes isEqual:@[@"msg.resend"]] && m.verify.fixes[0].without == 1);
    NSMutableArray *rows = [@[row(@"x", @"a.signal", @"from_the_future", @[])] mutableCopy];
    CHECK(after(m, rows, nil) == HisnStateCheckFailed && [m.verify.apps[0].result isEqual:@"unknown"]);
    [rows addObject:row(@"com.apple.WebKit.WebContent", @"", @"partial", @[@"xslt", @"/private/path", @9])];
    CHECK(after(m, rows, nil) == HisnStateUnsupported);
    CHECK([m.verify.apps[0].name isEqual:@"web"] && [m.verify.apps[0].failures isEqual:[NSSet setWithObject:@"xslt"]]);
    [rows addObject:row(@"com.apple.WebKit.WebContent", @"", @"not_loaded", @[])];
    CHECK(after(m, rows, nil) == HisnStateNotLoaded && m.verify.apps.count == 2 && m.verify.apps[0].rejectedImages == 4 && m.verify.workingCount == 0);
    [rows addObject:row(@"y", @"ph.telegra.Telegraph", @"outdated", @[])];
    CHECK(after(m, rows, nil) == HisnStateReopen && m.verify.apps.count == 3);
    CHECK(after(m, rows, @{@"reboot": @[@"profiled", @4]}) == HisnStateReboot && [m.verify.rebootFor isEqual:@[@"profiled"]]);
    CHECK(after(m, @[row(@"com.apple.WebKit.WebContent", @"", @"hidden", @[])], nil) == HisnStateNothingOpen); // of a system app: the user cannot close it
    NSString *settings = [PREFS stringByAppendingString:@".plist"];
    CHECK(m.running && [m.store setEnabled:NO]);
    stamp(settings, now); [m refresh];
    CHECK(m.state == HisnStateApplying);
    now += 20; [m refresh];
    CHECK(m.state == HisnStateNotApplied);
    put(@"/var/jb/etc/hisn/policy.conf", HSerializePolicy(m.store.policy)); [m refresh];
    CHECK(m.state == HisnStateOff && !m.running);
    put(@"/var/jb/etc/hisn/disabled", @"by hand\n"); [m refresh];
    CHECK(m.state == HisnStateKilled);
    put(@"/var/jb/etc/hisn/disabled", @"automatic: 3 crashes\n"); [m refresh];
    CHECK(m.state == HisnStateStoppedItself && [m.policy[@"enabled"] isEqual:@"0"]);
    put(@"/var/mobile/.eksafemode", @""); [m refresh];
    CHECK(m.state == HisnStateSafeMode);
    cut(@"/var/jb/usr/lib/TweakInject/HisnMedia.dylib"); [m refresh];
    CHECK(m.state == HisnStateMissing && [m.missing isEqual:@[@"HisnMedia.dylib"]] && (m.installed & HLibFiles) == (HLibWeb | HLibFix) && !m.running);
    cut(@"/var"); [m refresh];
    CHECK(m.state == HisnStateMissing && m.missing.count == 5 && !(m.installed & ~HLibSettings) && m.database == nil);

    // Without its filter nothing loads a library; without its function a feature of WebKit cannot be turned off.
    m = installed();
    cut(@"/var/jb/usr/lib/TweakInject/HisnFix.plist"); [m refresh];
    CHECK(m.state == HisnStateMissing && [m.missing isEqual:@[@"HisnFix.plist"]] && m.running && !(m.installed & HLibFix));
    NSUInteger changes = m.changes;
    put(@"/var/jb/etc/hisn/symbols.conf", [symbols() stringByReplacingOccurrencesOfString:@"webGL2" withString:@"x"]); [m refresh];
    CHECK(!(m.installed & HLibWebGL) && (m.installed & HLibWebAudio) && (m.installed & HLibExtras) && m.changes > changes);
    cut(@"/var/jb/etc/hisn/symbols.conf"); [m refresh];
    CHECK(!(m.installed & HLibFunctions));

    // Level 3, but WebKit's lockdown preference is gone.
    m = installed();
    [m.store setLevel:3];
    put(@"/var/jb/etc/hisn/policy.conf", HSerializePolicy(m.store.policy)); [m refresh];
    now += 60; [m refresh]; [m check:@"verify"];
    answer(@"verify", @{@"verify": @{@"applied": @NO, @"processes": @[row(@"com.apple.WebKit.WebContent", @"", @"partial", @[@"lockdown"])]}}); [m refresh];
    CHECK(m.state == HisnStateNotApplied && !(m.installed & HLibLockdown) && [m.verify.apps[0].failures containsObject:@"lockdown"]);

    // A small file whose text would take gigabytes: every level of nesting doubles it.
    m = installed();
    NSMutableData *bomb = [NSMutableData dataWithBytes:"bplist00\xd1\1\2Wweb_jit" length:19];
    uint8_t offsets[53] = {8, 11}, end[32] = {[6] = 1, [7] = 1, [15] = 53, [31] = 19 + 50 * 3 + 2};
    for (uint8_t i = 0; i < 50; i++) { offsets[2 + i] = 19 + i * 3; [bomb appendBytes:(uint8_t[]){0xa2, i + 3, i + 3} length:3]; }
    offsets[52] = 19 + 50 * 3;
    [bomb appendBytes:"Qx" length:2]; [bomb appendBytes:offsets length:53]; [bomb appendBytes:end length:32];
    put([PREFS stringByAppendingString:@".plist"], bomb);
    CHECK(m.store.settings[@"web_jit"]); // it can be read
    alarm(10); [m refresh]; alarm(0);
    CHECK(m.store.level == 1);

    // The settings file is damaged: what is in use stays, also after the next change.
    m = installed();
    NSMutableDictionary *mine = [HLevelDefaults(3) mutableCopy];
    mine[@"web.webrtc"] = @"0"; mine[@"exclude"] = @"com.example.a";
    put(@"/var/jb/etc/hisn/policy.conf", HSerializePolicy(mine));
    put(settings, @"damaged"); [m refresh];
    CHECK([m.store.policy isEqual:mine] && m.state == HisnStateChecking && [m.store rememberSetup] && [m.store rewrite] && [HBuildPolicy([NSDictionary dictionaryWithContentsOfFile:[root stringByAppendingString:settings]] ?: m.store.settings, 0, [NSMutableArray array])[@"level"] isEqual:@"3"]);
    CHECK([m.store setValue:@"1" forKey:@"web.webrtc"] && m.store.level == 3 && !m.store.changedKeys.count && [m.store.policy[@"exclude"] isEqual:@"com.example.a"]);

    m = installed();
    put(@"/var/jb/etc/hisn/policy.conf", @"\x01 damaged"); [m refresh];
    CHECK(m.state == HisnStateNotApplied && [m.policy isEqual:HLevelDefaults(1)]); // what the libraries do then
    put(@"/var/jb/etc/hisn/policy.conf", HSerializePolicy(HLevelDefaults(1)));
    chmod(at(@"/var/jb/etc/hisn/policy.conf").fileSystemRepresentation, 0666); [m refresh];
    CHECK(m.state == HisnStateNotApplied); // the libraries take no file that others can change
    chmod(at(@"/var/jb/etc/hisn/policy.conf").fileSystemRepresentation, 0644); [m refresh];
    CHECK(m.state != HisnStateNotApplied);
}

static void testRequests(void) {
    HisnMonitor *m = installed();
    // Nobody answers.
    now += 11; [m refresh];
    CHECK(m.state == HisnStateCheckFailed && [[m errorFor:@"verify"] isEqual:@"SC_NOSERVICE"] && ![m isChecking:@"verify"]);
    NSUInteger before = m.changes;
    [m refresh]; [m refresh];
    CHECK(m.changes == before && ![m isChecking:@"verify"]); // does not try again by itself
    // Running, then too slow.
    [m check:@"verify"];
    answer(@"verify", @{@"state": @"running"}); now += 15; [m refresh];
    CHECK([m isChecking:@"verify"] && m.state == HisnStateChecking);
    now += 6; [m refresh];
    CHECK([[m errorFor:@"verify"] isEqual:@"SC_FAILED"]);
    // Damaged, foreign, newer and failed answers.
    for (id bad in @[@"{", @"[]", @"", @"{\"schema\":1}", @"{\"schema\":2,\"id\":\"x\",\"state\":\"done\"}", @{@"schema": @1, @"id": @"other", @"state": @"done", @"verify": @{@"processes": @[]}}]) {
        [m check:@"verify"];
        put([PREFS stringByAppendingString:@".result-verify.json"], bad); [m refresh];
        CHECK([m isChecking:@"verify"]);
        now += 11; [m refresh];
        CHECK([m errorFor:@"verify"] && !m.verify);
    }
    for (NSDictionary *bad in @[@{@"state": @"failed"}, @{}, @{@"verify": @[]}, @{@"verify": @{@"processes": @5}}]) {
        [m check:@"verify"]; answer(@"verify", bad); [m refresh];
        CHECK([[m errorFor:@"verify"] isEqual:@"SC_FAILED"] && m.state == HisnStateCheckFailed);
    }
    CHECK(after(m, @[@"junk", @{}, @{@"process": @4}, row(@"p", @"b.WhatsApp", @"active", (id)@"x")], (id)@[]) == HisnStateWorking && m.verify.apps.count == 1 && !m.verify.fixes.count);
    // A result is not used after the policy changes, or for ever.
    NSTimeInterval changed = now + 100;
    stamp(@"/var/jb/etc/hisn/policy.conf", changed); [m refresh];
    CHECK(!m.verify && m.state == HisnStateChecking && [m isChecking:@"verify"]);
    CHECK(after(m, @[row(@"p", @"b.WhatsApp", @"active", @[])], nil) == HisnStateWorking);
    now += 601; [m refresh];
    CHECK(!m.verify && m.state == HisnStateChecking);
    after(m, @[], nil);
    // One request at a time.
    [m check:@"safety"]; [m check:@"verify"]; [m check:@"verify"];
    CHECK([request()[@"run"] isEqual:@"safety"] && [m isChecking:@"verify"]);
    answer(@"safety", @{@"scan": @{@"findings": @[], @"checks": @{@"paths": @4, @"hashes": @21}}, @"harden": @{@"access_risks": @[], @"summary": @{}}}); [m refresh];
    CHECK(m.safety && [request()[@"run"] isEqual:@"verify"]);
    answer(@"verify", @{@"verify": @{@"processes": @[]}}); [m refresh];
    CHECK(![m isChecking:@"verify"]);
    // Back on after an automatic stop.
    put(@"/var/jb/etc/hisn/disabled", @"automatic: x"); [m check:@"enable"];
    CHECK([request()[@"run"] isEqual:@"enable"] && [m isChecking:@"enable"]);
    cut(@"/var/jb/etc/hisn/disabled"); [m refresh]; [m refresh];
    CHECK(![m isChecking:@"enable"] && ![m errorFor:@"enable"] && m.state > HisnStateKilled);
    put(@"/var/jb/etc/hisn/disabled", @"x"); [m check:@"enable"]; now += 21; [m refresh];
    CHECK([[m errorFor:@"enable"] isEqual:@"SC_NOSERVICE"]);
    CHECK(![[HisnMonitor alloc] initWithRoot:root version:@"15.8.3" clock:^{ return now; }].hasLockdownMode);
    // The last safety result is still there after a restart of the app.
    CHECK([[[HisnMonitor alloc] initWithRoot:root version:@"16.5" clock:^{ return now; }] safety].hasScan);
}

static void testSafety(void) {
    HisnSafety *s = HisnParseSafety(@{@"clean": @NO, @"findings": @[@{@"kind": @"path", @"subject": @"/x"}, @{@"kind": @3}, @"junk"], @"checks": @{@"paths": @4, @"hashes": @21},
        @"note_items": @[@{@"code": @"not_running", @"subject": @"assistd"}, @{@"code": @"limit"}],
        @"device": @{@"uptime_days": @9, @"profiles": @[@{@"name": @"Work %@ %n", @"kind": @"mdm"}, @{}], @"shutdown_log": @{@"checked": @YES, @"entries": @12, @"suspicious": @[@"/private/var/db/x", @1]}}},
        @{@"summary": @{@"fixable": @7, @"manual": @2}, @"access_risks": @[@{@"id": @"ssh_password"}, @{@"id": @5}, @"x"]});
    CHECK(s.hasScan && s.hasHarden && s.hasProfiles && s.shutdownChecked && s.shutdownEntries == 12 && s.paths == 4 && s.hashes == 21);
    CHECK(s.findings.count == 3 && [s.findings[1].kind isEqual:@"other"] && [s.findings[2].kind isEqual:@"shutdown"] && s.profiles.count == 2 && s.notes.count == 2);
    CHECK([s.accessRisks isEqual:@[@"ssh_password"]] && s.reviewCount == 6); // profiles are not counted
    // Whatever is missing is never reported as fine.
    s = HisnParseSafety(@{@"clean": @YES}, @"x");
    CHECK(s && !s.hasScan && !s.hasHarden && !s.hasProfiles && !s.shutdownChecked);
    s = HisnParseSafety(@{@"findings": @{}, @"checks": @5, @"device": @[]}, @{@"summary": @{}, @"access_risks": @5});
    CHECK(s && !s.hasScan && !s.hasHarden && !s.hasProfiles);
    s = HisnParseSafety(@{@"device": @{@"profiles": @[]}, @"note_items": @[@{@"code": @"profiles_unreadable"}]}, nil);
    CHECK(s && !s.hasProfiles); // the empty list means "not read" then, not "none installed"
    for (id junk in @[@5, @[], NSNull.null, @"x"]) CHECK(!HisnParseSafety(junk, junk) && !HisnParseVerify(junk));
    CHECK(!HisnParseSafety(nil, nil) && !HisnParseVerify(nil));
}

static void testReport(void) {
    HisnMonitor *m = installed();
    CHECK(![m reportWith:nil]); // nothing without a check
    put(@"/var/jb/usr/share/hisn/devices.json", @{@"devices": @[@{@"ios": @"16.5", @"cpu": HProcessor(), @"hisn": @HISN_VERSION, @"developer": @HISN_VERSION, @"confirmed": @YES, @"levels": @[@1, @2]}]});
    HisnVerify *v = HisnParseVerify(@{@"processes": @[], @"report": @[@"Hisn report 1", @"ios 16.5 20F66", @5, @"", @"<b>", @"two\nlines", @"settings level=1 web.webgl=0"]});
    CHECK([v.report isEqual:(@[@"Hisn report 1", @"ios 16.5 20F66", @"settings level=1 web.webgl=0"])]);
    CHECK([HisnProbeLines(@"{\"on\":[\"wasm\",\"webgl\",5,\"<b>\"],\"off\":[],\"odd\":[]}") isEqual:(@[@"web-off none", @"web-odd none"])]); // the line with <b> is not plain
    CHECK([HisnProbeLines(@"{\"on\":[\"wasm\",\"webgl\"],\"off\":[\"ar-link\"],\"odd\":[]}") isEqual:(@[@"web-on wasm webgl", @"web-off ar-link", @"web-odd none"])]);
    CHECK(!HisnProbeLines(nil) && !HisnProbeLines(@"[]") && !HisnProbeLines(@"{}") && !HisnProbeLines(@"junk"));
    [m check:@"verify"];
    answer(@"verify", @{@"verify": @{@"processes": @[], @"report": @[@"Hisn report 1", @"ios 16.5 20F66"]}});
    [m refresh];
    CHECK([[m reportWith:@[@"web-on wasm"]] isEqual:@"Hisn report 1\nios 16.5 20F66\nweb-on wasm\nend"]);
    // one more look when the running one began too early, and only one more
    [m check:@"verify"]; NSString *first = request()[@"id"];
    [m check:@"verify"]; [m checkAgain:@"verify"]; [m checkAgain:@"verify"];
    answer(@"verify", @{@"verify": @{@"processes": @[], @"report": @[@"Hisn report 1", @"ios 16.5 20F66"]}});
    [m refresh]; CHECK([m isChecking:@"verify"] && ![request()[@"id"] isEqual:first]);
    answer(@"verify", @{@"verify": @{@"processes": @[], @"report": @[@"Hisn report 1", @"ios 16.5 20F66"]}});
    [m refresh]; CHECK(![m isChecking:@"verify"]);
    HisnMonitor *(^device)(NSString *) = ^(NSString *version) {
        HisnMonitor *d = [[HisnMonitor alloc] initWithRoot:root version:version clock:^{ return now; }];
        d.model = @"iPhone14,7"; d.build = @"20F66"; // not those of the Mac
        return d;
    };
    HisnMonitor *here = device(@"16.5"), *other = device(@"17.0");
    CHECK(here.support.state == HSupportTested && here.support.level == 2 && here.confirmed && other.support.state == HSupportUnconfirmed && !other.confirmed && device(@"17.4").support.state == HSupportOutside);
    CHECK(here.otherJailbreak);
    put(@"/var/jb/basebin/.version", @"3.0.13");
    CHECK(!here.otherJailbreak);
}

// "name=value" for every line of "What differs on your iOS"
static NSArray *differs(NSString *version, BOOL airdrop) {
    NSMutableArray *out = [NSMutableArray array];
    for (NSArray<NSString *> *line in HisnExceptions(version, airdrop)) [out addObject:[NSString stringWithFormat:@"%@=%@", line[0], line[1]]];
    return out;
}

static void testExceptions(void) {
    CHECK([differs(@"16.5", YES) isEqual:(@[@"WEB_ANIMATION=SP_NOT_NEEDED", @"WEB_HISTORY=SP_NOT_NEEDED"])]);
    CHECK([differs(@"15.0", NO) isEqual:(@[@"WEB_MATHML=SP_UNAVAILABLE", @"WEB_SANDBOX=SP_UNAVAILABLE", @"WEB_NATIVE_LOCKDOWN=SP_UNAVAILABLE", @"AIRDROP_ASK=SP_UNAVAILABLE", @"SP_PDF=SP_UNAVAILABLE", @"WEB_COLOR=SP_NOT_NEEDED"])]);
    CHECK([differs(@"17.2", YES) containsObject:@"WEB_SANDBOX=SP_BY_IOS"] && [differs(@"17.2", YES) containsObject:@"MEDIA_TYPES=SP_PARTLY"] && ![differs(@"17.1", YES) containsObject:@"MEDIA_TYPES=SP_PARTLY"]);
    CHECK(HisnProtectionHere(@"web.mathml", @"15.3.1", YES) == HisnHereUnavailable && HisnProtectionHere(@"web.mathml", @"15.4", YES) == HisnHereYes);
    CHECK(HisnProtectionHere(@"WEB_COLOR", @"16.3", YES) == HisnHereNotNeeded && HisnProtectionHere(@"WEB_COLOR", @"16.4", YES) == HisnHereYes && HisnProtectionHere(@"NET_TLS_LEAF", @"18.7.1", YES) == HisnHereYes);
    // The same settings as "weaker than level 1" in tests/compat/test_reports.py.
    NSDictionary *(^with)(NSString *, NSString *) = ^(NSString *key, NSString *value) { NSMutableDictionary *p = [HLevelDefaults(1) mutableCopy]; p[key] = value; return p; };
    CHECK(!HisnWeakerThanLevel1(HLevelDefaults(1)) && !HisnWeakerThanLevel1(HLevelDefaults(4)) && !HisnWeakerThanLevel1(with(@"web.webgl", @"0")) && !HisnWeakerThanLevel1(with(@"web.jit", @"off")) && !HisnWeakerThanLevel1(with(@"web.webgl", @"1")));
    CHECK(HisnWeakerThanLevel1(with(@"text.glyphs", @"0")) && HisnWeakerThanLevel1(with(@"web.jit", @"full")) && !HisnWeakerThanLevel1(with(@"airdrop.ask", @"1")));
    // Every switch that the Advanced page hides on a version is named here as well.
    for (NSString *v in @[@"15.0", @"15.4", @"16.0", @"16.5", @"17.0", @"17.2", @"18.3.1", @"26.0"])
        for (NSUInteger i = 0; i < HisnSwitchCount; i++) {
            NSString *key = HisnSwitches[i].key;
            if (HisnSwitchHere(key, v) && HisnFixNeeded(key, v)) continue;
            CHECK([[differs(v, HAirDropCanAsk()) componentsJoinedByString:@" "] containsString:[HisnTitleKey(key) stringByAppendingString:@"="]]);
        }
}

// docs/VERSIONS.md "Protections by version" says for each release what the app says. A cell is "yes" or "yes, iOS from 16.5".
static NSComparisonResult release(NSString *a, NSString *b) { return HVersionCompare(a, b); }
static void testVersionsTable(void) {
    NSString *doc = [NSString stringWithContentsOfFile:@"../docs/VERSIONS.md" encoding:NSUTF8StringEncoding error:NULL];
    NSRange start = [doc rangeOfString:@"## Protections by version\n\n"];
    CHECK(start.length);
    if (!start.length) return;
    NSString *table = [[doc substringFromIndex:NSMaxRange(start)] componentsSeparatedByString:@"\n\n"][0];
    NSArray<NSString *> *lines = [table componentsSeparatedByString:@"\n"];
    NSArray<NSString *> *bands = [lines[0] componentsSeparatedByString:@"|"];
    NSDictionary *words = @{@"yes": @(HisnHereYes), @"check": @(HisnHereYes), @"pages": @(HisnHereYes), @"web": @(HisnHerePartly), @"iOS": @(HisnHereByIOS), @"–": @(HisnHereUnavailable)};
    NSMutableSet *seen = [NSMutableSet set];
    for (NSString *line in [lines subarrayWithRange:NSMakeRange(2, lines.count - 2)]) {
        NSArray<NSString *> *cells = [line componentsSeparatedByString:@"|"];
        NSRange a = [line rangeOfString:@"<!--"], b = [line rangeOfString:@"-->"];
        CHECK(a.length && b.length && cells.count == bands.count);
        if (!a.length || !b.length || cells.count != bands.count) continue;
        NSArray<NSString *> *ids = [[line substringWithRange:NSMakeRange(NSMaxRange(a), b.location - NSMaxRange(a))] componentsSeparatedByString:@" "];
        [seen addObjectsFromArray:ids];
        for (NSUInteger i = 3; i + 1 < cells.count; i++) {
            NSArray<NSString *> *ends = [[bands[i] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet] componentsSeparatedByString:@"–"];
            NSArray<NSString *> *parts = [[cells[i] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet] componentsSeparatedByString:@", "];
            NSString *first = ends[0], *after = [ends.lastObject stringByAppendingString:@".99"];
            NSUInteger releases = 0;
            for (NSNumber *major in @[@15, @16, @17, @18, @26]) for (int minor = 0; minor < 9; minor++) for (int patch = 0; patch < 14; patch++) {
                NSString *v = [NSString stringWithFormat:@"%@.%d.%d", major, minor, patch];
                if (release(v, first) == NSOrderedAscending || release(v, after) != NSOrderedAscending || !HSupportCovers(v, @"", @"arm64e")) continue;
                releases++;
                NSString *word = parts[0];
                for (NSUInteger k = 1; k < parts.count; k++) {
                    NSArray<NSString *> *p = [parts[k] componentsSeparatedByString:@" from "];
                    if (p.count == 2 && release(v, p[1]) != NSOrderedAscending) word = p[0];
                }
                for (NSString *name in ids) {
                    HisnHere is = HisnProtectionHere(name, v, YES);
                    if (is == HisnHereNotNeeded) is = HisnHereByIOS; // the table has one word for both
                    if (![words[word] isEqual:@(is)]) { CHECK(!"cell"); printf("  %s on %s: table says %s, app says %ld\n", name.UTF8String, v.UTF8String, word.UTF8String, (long)is); goto next; }
                }
            }
            CHECK(releases);
        next:;
        }
    }
    // every protection with a switch or a patch has a row
    for (NSUInteger i = 0; i < HisnSwitchCount; i++) for (NSString *m in [(HisnSwitches[i].mitigations ?: HisnSwitches[i].key) componentsSeparatedByString:@" "]) CHECK([seen containsObject:m]);
}

static void testAutomaticChecks(void) {
    HisnMonitor *m = installed();
    now += 11; [m refresh];
    CHECK([m errorFor:@"verify"]); // no answer
    // The settings change, and the check that starts by itself works: the old error is gone, and later checks start again.
    now += 5; stamp(@"/var/jb/etc/hisn/policy.conf", now); [m refresh];
    CHECK([m isChecking:@"verify"]);
    answer(@"verify", @{@"verify": @{@"processes": @[row(@"p", @"b.WhatsApp", @"active", @[])]}}); [m refresh];
    CHECK(m.state == HisnStateWorking && ![m errorFor:@"verify"]);
    // A restart without an answer is no longer shown after a good check, and the other way round.
    for (NSArray *order in @[@[@"restart", @"verify"], @[@"verify", @"restart"]]) {
        [m check:order[0]]; now += 11; [m refresh];
        CHECK([m errorFor:order[0]]);
        [m check:order[1]]; answer(order[1], @{@"verify": @{@"processes": @[row(@"p", @"b.WhatsApp", @"active", @[])]}}); [m refresh];
        CHECK(![m errorFor:@"verify"] && ![m errorFor:@"restart"]);
    }
    now += 601; [m refresh];
    CHECK(m.state == HisnStateChecking && [m isChecking:@"verify"]);
    answer(@"verify", @{@"verify": @{@"processes": @[]}}); [m refresh];
    // "Not applied" while the settings are being applied is asked again, and once more only.
    [m.store rewrite]; now += 60; stamp([PREFS stringByAppendingString:@".plist"], now); now += 1; [m check:@"verify"];
    answer(@"verify", @{@"verify": @{@"applied": @NO, @"processes": @[]}}); [m refresh];
    CHECK(m.state == HisnStateChecking && [m isChecking:@"verify"]);
    now += 4; answer(@"verify", @{@"verify": @{@"applied": @NO, @"processes": @[]}}); [m refresh];
    CHECK(m.state == HisnStateNotApplied && ![m isChecking:@"verify"]);
    now += 60; stamp([PREFS stringByAppendingString:@".plist"], now); [m refresh]; // "Check Now" writes the settings again
    CHECK(m.state == HisnStateChecking && [m isChecking:@"verify"]);
    now += 4; answer(@"verify", @{@"verify": @{@"applied": @YES, @"processes": @[]}}); [m refresh];
    CHECK(m.state == HisnStateNothingOpen);
}

static void testLevelLines(void) {
    NSArray *versions = @[@"15.0", @"15.8.3", @"16.0", @"16.5", @"17.0", @"17.1.2", @"17.2", @"18.7.1", @"26.0"];
    NSString *(^all)(NSString *) = ^(NSString *key) {
        NSMutableArray *a = [NSMutableArray array];
        for (NSString *v in versions) [a addObject:HisnLevelLine(key, v) ?: @"-"];
        return [a componentsJoinedByString:@" "];
    };
    CHECK([all(@"LV1_GAIN_1") isEqual:@"LV1_GAIN_1 LV1_GAIN_1 LV1_GAIN_1 LV1_GAIN_1 LV1_GAIN_1 LV1_GAIN_1 LV1_GAIN_1_17 LV1_GAIN_1_17 LV1_GAIN_1_17"]);
    CHECK([all(@"LV1_GAIN_2") isEqual:@"- - LV1_GAIN_2 LV1_GAIN_2 - - - - -"]);
    CHECK([all(@"LV4_COST_2") isEqual:@"- - - LV4_COST_2 LV4_COST_2 LV4_COST_2 LV4_COST_2 LV4_COST_2 LV4_COST_2"]);
    CHECK([all(@"LV1_COST_2") isEqual:@"- - LV1_COST_2 LV1_COST_2 LV1_COST_2 LV1_COST_2 LV1_COST_2 LV1_COST_2 LV1_COST_2"]);
    CHECK([HisnLevelLine(@"LV4_GAIN_OLD", @"15.3.1") isEqual:@"LV4_GAIN_OLD_15"] && !HisnLevelLine(@"LV4_COST_OLD", @"15.3.1")); // MathML stays on before 15.4
    CHECK([HisnLevelLine(@"LV4_GAIN_OLD", @"15.4") isEqual:@"LV4_GAIN_OLD"] && [HisnLevelLine(@"LV4_COST_OLD", @"15.4") isEqual:@"LV4_COST_OLD"]);
}

// Every way through the questions of Quick Setup, on versions with and without Lockdown Mode.
static void walk(HisnSetup *(^make)(void), NSArray<NSNumber *> *path, void (^end)(HisnSetup *, NSArray<NSNumber *> *)) {
    HisnSetup *s = make();
    for (NSNumber *strong in path) {
        for (HisnQuestion *q in s.questions) if (![s given:q]) { [s answer:q strong:strong.boolValue]; break; }
    }
    if (s.finished) { end(s, path); return; }
    walk(make, [path arrayByAddingObject:@NO], end);
    walk(make, [path arrayByAddingObject:@YES], end);
}

static void testSetup(void) {
    HisnStore *store = [[HisnStore alloc] initWithPath:at(@"/setup.plist")];
    NSString *(^rank)(NSString *, NSString *) = ^(NSString *key, NSString *value) { // the first level that has this value
        for (NSInteger l = 1; l <= HISN_LEVELS; l++) if ([HLevelDefaults(l)[key] isEqual:value]) return [NSString stringWithFormat:@"%ld", (long)l];
        return @"-";
    };
    for (NSString *version in @[@"15.4.1", @"16.5", @"18.7.1"]) {
        HisnSetup *(^make)(void) = ^{ return [[HisnSetup alloc] initWithPolicy:HLevelDefaults(1) version:version]; };
        __block NSUInteger ways = 0, longest = 0, shortest = 99;
        __block BOOL sound = YES, saves = YES;
        NSMutableSet *results = [NSMutableSet set];
        walk(make, @[], ^(HisnSetup *s, NSArray<NSNumber *> *path) {
            NSDictionary *p = s.policy;
            ways++; longest = MAX(longest, path.count); shortest = MIN(shortest, path.count);
            [results addObject:p];
            for (NSString *k in HisnChoiceKeys()) sound &= ![rank(k, p[k]) isEqual:@"-"]; // only values that a level has, so nothing below level 1
            put(@"/setup.plist", [NSPropertyListSerialization dataWithPropertyList:@{@"level": @3, @"web_xslt": @YES, @"enabled": @NO, @"exclude": @"a.b"} format:NSPropertyListXMLFormat_v1_0 options:0 error:NULL]);
            saves &= [store usePolicy:p] && store.knowsSetup && [store.settings[@"exclude"] isEqual:@"a.b"];
            NSMutableDictionary *want = [p mutableCopy]; want[@"exclude"] = @"a.b";
            saves &= [store.policy isEqual:want] && store.changedKeys.count == [store.settings.allKeys filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"SELF CONTAINS '_'"]].count;
            HisnSetup *again = [[HisnSetup alloc] initWithPolicy:store.policy version:version]; // the settings give the same answers
            NSUInteger i = 0;
            for (HisnQuestion *q in s.questions) { if (q.strong.count) saves &= [[again answerTo:q] isEqual:path[i]]; i++; }
            if (![path containsObject:@YES]) sound &= [p isEqual:HLevelDefaults(1)];
            if (![path containsObject:@NO] && ![version hasPrefix:@"15"]) sound &= [p isEqual:HLevelDefaults(HISN_LEVELS)];
        });
        CHECK(sound && saves);
        CHECK(longest <= 10 && ways > 30 && results.count == ways / 2); // only the first question changes no setting
        CHECK(shortest == ([version hasPrefix:@"15"] ? 9u : 7u));
    }
    // iOS 15 after level 4: "keep everything working" leaves nothing of it behind.
    HisnSetup *s = [[HisnSetup alloc] initWithPolicy:HLevelDefaults(4) version:@"15.4.1"];
    for (HisnQuestion *q in s.questions) [s answer:q strong:NO];
    CHECK(s.finished && [s.policy isEqual:HLevelDefaults(1)]);
    // An own change that no question is about stays; one that a question is about is replaced.
    s = [[HisnSetup alloc] initWithPolicy:HBuildPolicy(@{@"web_jit": @"full", @"media_types": @NO}, 0, [NSMutableArray array]) version:@"16.5"];
    HisnQuestion *speed = s.questions[1];
    CHECK(![s answerTo:speed] && ![s suggestionFor:speed] && s.questions.count == 9);
    [s answer:s.questions[0] strong:YES];
    CHECK([s suggestionFor:speed] && ![s given:speed]);
    [s answer:speed strong:NO];
    CHECK([s.policy[@"web.jit"] isEqual:@"baseline"] && [s.policy[@"media.types"] isEqual:@"0"]);
    [s answer:speed strong:YES];
    CHECK(s.questions.count == 10 && [[s policyWith:s.questions[2] strong:YES][@"web.webgl"] isEqual:@"0"] && [[s policyWith:s.questions[2] strong:NO][@"web.webgl"] isEqual:@"1"]);
    [s answer:s.questions[2] strong:YES];
    CHECK(s.questions.count == 7 && !s.finished); // what Lockdown Mode includes is not asked
    // Another first answer brings other suggestions, so the rest is asked again; the old answers are marked, not lost.
    s = [[HisnSetup alloc] initWithPolicy:HLevelDefaults(1) version:@"16.5"];
    [s answer:s.questions[0] strong:NO];
    [s answer:s.questions[1] strong:NO];
    [s answer:s.questions[2] strong:YES];
    [s answer:s.questions[0] strong:NO]; // the same answer changes nothing
    CHECK([s given:s.questions[2]]);
    [s answer:s.questions[0] strong:YES];
    CHECK([s given:s.questions[0]] && ![s given:s.questions[1]] && ![s given:s.questions[2]] && !s.finished);
    CHECK([[s answerTo:s.questions[1]] isEqual:@NO] && [[s answerTo:s.questions[2]] isEqual:@YES] && [s suggestionFor:s.questions[2]]);
    // Closed without an answer: remembered, and nothing else changes.
    put(@"/setup.plist", [NSPropertyListSerialization dataWithPropertyList:@{@"level": @2} format:NSPropertyListXMLFormat_v1_0 options:0 error:NULL]);
    CHECK(!store.knowsSetup && [store rememberSetup] && store.knowsSetup && [store.settings isEqual:(@{@"level": @2, @"setup": @YES})] && !store.usedSetup);
    CHECK([store usePolicy:HLevelDefaults(2)] && store.usedSetup);
}

// What Advanced shows on each version.
static void testSwitches(void) {
    NSString *(^hidden)(NSString *) = ^(NSString *version) {
        NSMutableArray *a = [NSMutableArray array];
        for (NSUInteger i = 0; i < HisnSwitchCount; i++) if (!HisnSwitchHere(HisnSwitches[i].key, version)) [a addObject:HisnSwitches[i].key];
        return [[a sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@" "];
    };
    CHECK([hidden(@"15.3") isEqual:@"web.mathml web.native_lockdown web.sandbox"] && [hidden(@"15.8.3") isEqual:@"web.native_lockdown web.sandbox"]);
    CHECK([hidden(@"16.0") isEqual:@""] && [hidden(@"16.7.10") isEqual:@""] && [hidden(@"17.0") isEqual:@"web.sandbox"] && [hidden(@"26.0.1") isEqual:@"web.sandbox"]);
}

// An iOS whose AirDrop has no switch: nothing offers it, asks about it or promises it.
static int testWithoutAirDrop(void) {
    CHECK(!HAirDropCanAsk() && !HisnSwitchHere(@"airdrop.ask", @"16.5") && !HisnLevelLine(@"LV2_GAIN_5", @"16.5") && !HisnLevelLine(@"LV2_COST_5", @"16.5"));
    for (NSInteger l = 1; l <= HISN_LEVELS; l++) CHECK([HLevelDefaults(l)[@"airdrop.ask"] isEqual:@"0"]);
    CHECK([HBuildPolicy(@{@"level": @2, @"airdrop_ask": @YES}, 0, [NSMutableArray array])[@"airdrop.ask"] isEqual:@"0"]);
    for (HisnQuestion *q in [[HisnSetup alloc] initWithPolicy:HLevelDefaults(1) version:@"16.5"].questions) CHECK(![q.key isEqual:@"AIRDROP"]);
    printf("without AirDrop's switch: %d checks, %d failures\n", checks, failures);
    return failures != 0;
}

// Every description can be drawn and stays inside its square, and every icon that a page asks for exists.
static void testIcons(void) {
    enum { SIDE = 96 };
    for (NSString *name in HisnIconNames()) {
        CGContextRef c = CGBitmapContextCreate(NULL, SIDE, SIDE, 8, SIDE, NULL, (CGBitmapInfo)kCGImageAlphaOnly);
        BOOL ok = HisnDrawIcon(c, name, SIDE);
        const uint8_t *p = CGBitmapContextGetData(c);
        NSUInteger ink = 0, edge = 0;
        for (int i = 0; i < SIDE * SIDE; i++) { ink += p[i] > 0; if (i % SIDE == 0 || i % SIDE == SIDE - 1 || i < SIDE || i >= SIDE * (SIDE - 1)) edge += p[i] > 0; }
        CGContextRelease(c);
        if (!ok || ink < 200 || (edge && ![name isEqual:@"padlock"])) { fprintf(stderr, "icon %s\n", name.UTF8String); CHECK(NO); }
    }
    CHECK(HisnIconNames().count > 40 && !HisnHasIcon(@"x.y") && !HisnHasIcon(nil));
    NSSet *apple = [NSSet setWithArray:@[@"checkmark.circle", @"checkmark.circle.fill", @"exclamationmark.triangle.fill", @"minus.circle", @"circle", @"circle.dashed"]]; // plain marks for yes, no and unknown
    NSRegularExpression *used = [NSRegularExpression regularExpressionWithPattern:@"symbol(?: = |:)@\"([^\"%]+)\"" options:0 error:NULL];
    NSUInteger n = 0;
    for (NSString *f in [NSFileManager.defaultManager contentsOfDirectoryAtPath:@"." error:NULL]) {
        if (![f hasSuffix:@".m"]) continue;
        NSString *s = [NSString stringWithContentsOfFile:f encoding:NSUTF8StringEncoding error:NULL];
        for (NSTextCheckingResult *r in [used matchesInString:s options:0 range:NSMakeRange(0, s.length)]) {
            NSString *name = [s substringWithRange:[r rangeAtIndex:1]];
            n++;
            if (!HisnHasIcon(name) && ![apple containsObject:name]) { fprintf(stderr, "%s asks for the icon %s\n", f.UTF8String, name.UTF8String); CHECK(NO); }
        }
    }
    CHECK(n > 30);
}

static NSArray *specifiers(NSString *s) { // "%@" or "%1$@"; anything else after a sign that is not "%%" is returned as it is
    NSMutableArray *out = [NSMutableArray array];
    NSRegularExpression *re = [NSRegularExpression regularExpressionWithPattern:@"%(\\d+\\$)?@" options:0 error:NULL];
    for (NSTextCheckingResult *r in [re matchesInString:s options:0 range:NSMakeRange(0, s.length)]) [out addObject:[s substringWithRange:r.range]];
    return [out sortedArrayUsingSelector:@selector(compare:)];
}

// A sentence under a fact of a CVE page must add something to the line above it.
static void testExplanations(void) {
    HisnEntry *(^entry)(NSString *, NSString *, NSString *, NSString *) = ^(NSString *component, NSString *part, NSString *bug, NSString *impact) {
        HisnEntry *e = [HisnEntry new];
        e.component = component;
        e.part = part;
        e.bug = bug;
        e.impact = impact;
        return e;
    };
    HisnEntry *kernel = entry(@"Kernel", @"kernel", @"uaf", @"Code execution");
    CHECK(HisnExplains(kernel, @"part") && HisnExplains(kernel, @"bug") && HisnExplains(kernel, @"imp") && HisnShowsBug(kernel));
    // Apple's own name says it already, or Hisn knows nothing about the part.
    CHECK(!HisnExplains(entry(@"Weather", @"weather", @"uaf", @"Other"), @"part") && !HisnExplains(entry(@"Safari", @"web_safari", @"uaf", @"Other"), @"part"));
    CHECK(!HisnExplains(entry(@"Automation", @"system", @"uaf", @"Other"), @"part"));
    CHECK(HisnExplains(entry(@"802.1X", @"wifi", @"uaf", @"Other"), @"part") && HisnExplains(entry(@"IOHIDFamily", @"input", @"uaf", @"Other"), @"part"));
    HisnEntry *bare = entry(@"Kernel", @"kernel", @"unknown", @"Other");
    CHECK(!HisnExplains(bare, @"bug") && !HisnExplains(bare, @"imp") && HisnShowsBug(bare));
    // The impact row says the same.
    CHECK(!HisnShowsBug(entry(@"Kernel", @"kernel", @"dos", @"Crash / denial of service")) && HisnShowsBug(entry(@"Kernel", @"kernel", @"dos", @"Data exposure")));
    CHECK(!HisnShowsBug(entry(@"Siri", @"siri", @"lock", @"Lock screen / physical access")) && HisnShowsBug(entry(@"Siri", @"siri", @"lock", @"Data exposure")));
    CHECK(!HisnShowsBug(entry(@"Kernel", @"kernel", @"", @"Other")));
}

static void testStrings(void) {
    NSDictionary *en = [NSDictionary dictionaryWithContentsOfFile:@"Resources/en.lproj/Localizable.strings"];
    CHECK(en.count);
    // Settings, tool and libraries know the same settings, and each has a title and a line below it.
    CHECK(HisnChoiceKeys().count + 3 == HPolicyKeys().count); // enabled, level and exclude have no row in Advanced
    for (NSString *k in HisnChoiceKeys()) {
        void (^need)(BOOL, NSString *) = ^(BOOL ok, NSString *what) { checks++; if (!ok) { failures++; printf("FAIL setting %s: %s\n", k.UTF8String, what.UTF8String); } };
        NSString *title = HisnTitleKey(k), *sub = [title stringByAppendingString:@"_SUB"], *icon = HisnIconFor(k);
        need([HPolicyKeys() containsObject:k], @"add it to kSettings in tool/HCore.m");
        need(en[title] != nil, [NSString stringWithFormat:@"add the text %@ to Localizable.strings in every language", title]);
        need([k isEqual:@"web.jit"] || en[sub], [NSString stringWithFormat:@"add the text %@ to Localizable.strings in every language", sub]);
        need(![icon isEqual:@"switches"] && HisnHasIcon(icon), @"add an icon to HisnIconFor in prefs/HisnLogic.m and draw it in prefs/HisnIcons.m");
    }
    NSUInteger languages = 0;
    NSDictionary *words = [NSDictionary dictionaryWithContentsOfFile:@"Resources/en.lproj/CVE.strings"]; // the explanations of the CVEs
    CHECK(words.count);
    for (NSString *d in [NSFileManager.defaultManager contentsOfDirectoryAtPath:@"Resources" error:NULL]) {
        if (![d.pathExtension isEqual:@"lproj"]) continue;
        languages++;
        for (NSDictionary *own in @[en, words]) {
            NSString *name = own == en ? @"Localizable" : @"CVE";
            NSDictionary *other = [NSDictionary dictionaryWithContentsOfFile:[NSString stringWithFormat:@"Resources/%@/%@.strings", d, name]];
            NSMutableSet *differ = [NSMutableSet setWithArray:own.allKeys], *extra = [NSMutableSet setWithArray:other.allKeys];
            [differ minusSet:extra];
            [extra minusSet:[NSSet setWithArray:own.allKeys]];
            [differ unionSet:extra];
            for (NSString *k in other) {
                NSArray *want = specifiers(own[k] ?: @"");
                NSString *rest = other[k];
                for (NSString *f in want) rest = [rest stringByReplacingOccurrencesOfString:f withString:@""];
                // A second kind of "%" would be read as a format when the string has arguments.
                if (![specifiers(other[k]) isEqual:want] || (want.count && [rest containsString:@"%"]) || ![other[k] length]) [differ addObject:k];
            }
            checks++;
            if (!other || differ.count) { failures++; printf("FAIL %s/%s: %s\n", d.UTF8String, name.UTF8String, [[differ.allObjects sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@" "].UTF8String); }
        }
    }
    CHECK(languages >= 2);

    // The strings that the real database and the code ask for.
    NSData *file = [NSData dataWithContentsOfFile:@"../db/hisn-db.json"];
    NSDictionary *db = file ? [NSJSONSerialization JSONObjectWithData:file options:0 error:NULL] : nil;
    NSMutableSet *asked = [NSMutableSet set];
    for (NSDictionary *c in db[@"cves"]) {
        [asked addObject:[@"area." stringByAppendingString:c[@"surface"]]];
        for (NSString *kind in @[@"part", @"bug", @"imp"]) [asked addObject:[NSString stringWithFormat:@"%@.%@.text", kind, c[kind]]];
        for (NSString *kind in @[@"bug", @"imp"]) [asked addObject:[NSString stringWithFormat:@"%@.%@", kind, c[kind]]];
        if (c[@"via"]) [asked addObject:[@"via." stringByAppendingString:c[@"via"]]];
        // A part of the browser has its own name. Brotli counts as "web" because web pages use it, but it is not a part of the browser.
        if ([c[@"surface"] isEqual:@"web"] && ![c[@"part"] isEqual:@"archives"]) [asked addObject:[NSString stringWithFormat:@"part.%@", c[@"part"]]];
    }
    NSMutableSet *missing = [asked mutableCopy], *unused = [NSMutableSet setWithArray:words.allKeys];
    [missing minusSet:[NSSet setWithArray:words.allKeys]];
    [unused minusSet:asked];
    checks++;
    if (missing.count) { failures++; printf("FAIL no text in CVE.strings: %s\n", [missing.allObjects componentsJoinedByString:@" "].UTF8String); }
    for (NSString *k in unused) if (![k hasPrefix:@"bug."] && ![k hasPrefix:@"via."] && ![k hasPrefix:@"imp."]) { failures++; printf("FAIL unused text in CVE.strings: %s\n", k.UTF8String); } // the rules can still give the others
    // Whatever a level closes or makes harder must name the setting that does it.
    for (NSInteger level = 1; db && level <= HISN_LEVELS; level++)
        for (HisnEntry *e in [HisnReport reportWithDatabase:db version:@"16.5" policy:HLevelDefaults(level) installed:HLibAll].entries)
            if (e.status <= HisnStatusReduced && !e.causes.count) { failures++; printf("FAIL no setting named for %s at level %ld\n", e.cveID.UTF8String, (long)level); }
    NSMutableString *code = [NSMutableString string];
    for (NSString *f in [NSFileManager.defaultManager contentsOfDirectoryAtPath:@"." error:NULL])
        if ([f.pathExtension isEqual:@"m"]) [code appendString:[NSString stringWithContentsOfFile:f encoding:NSUTF8StringEncoding error:NULL]];
    NSRegularExpression *used = [NSRegularExpression regularExpressionWithPattern:@"HisnL\\(@\"([A-Za-z0-9_]+)\"\\)" options:0 error:NULL];
    for (NSTextCheckingResult *r in [used matchesInString:code options:0 range:NSMakeRange(0, code.length)]) {
        NSString *k = [code substringWithRange:[r rangeAtIndex:1]];
        if (!en[k]) { failures++; printf("FAIL no string %s\n", k.UTF8String); }
    }
    for (NSString *k in @[@"JIT_BASELINE_HOW", @"JIT_OFF_HOW", @"ST_BLOCKED_TEXT", @"ST_REPAIRED_TEXT", @"ST_REDUCED_TEXT", @"ST_GENERAL_TEXT", @"ST_DETECT_TEXT", @"ST_NONE_TEXT"]) // names that the code puts together
        if (!en[k]) { failures++; printf("FAIL no string %s\n", k.UTF8String); }
    CHECK([HisnSubKey(@"media.types", @"17.1.2") isEqual:@"MEDIA_TYPES_SUB"] && [HisnSubKey(@"media.types", @"17.2") isEqual:@"MEDIA_TYPES_SUB_17"]);
    CHECK([HisnSubKey(@"web.webgl", @"18.0") isEqual:@"WEB_WEBGL_SUB"]);
    for (NSString *f in @[@"jit", @"features", @"extras", @"pdf", @"policy", @"iokit", @"xslt", @"types", @"hooks", @"msg", @"net.tls_leaf", @"lock.usb", @"shared", @"fonts", @"lockdown"]) CHECK(en[HisnTitleKeyForFailure(f) ?: @""]);
    for (NSString *k in en) { // unused strings; the ones that the code puts together are listed here
        if ([code containsString:[NSString stringWithFormat:@"@\"%@\"", k]]) continue;
        BOOL built = NO;
        for (NSString *p in @[@"LEVEL_", @"LV1_", @"LV2_", @"LV3_", @"LV4_", @"SU_", @"OA_", @"SC_FIND_", @"SC_PROFILE_", @"SC_N_", @"JIT_"]) built |= [k hasPrefix:p];
        for (NSString *c in HisnChoiceKeys()) built |= [k hasPrefix:HisnTitleKey(c)];
        if ([k hasSuffix:@"_TEXT"]) built |= [code containsString:[NSString stringWithFormat:@"@\"%@\"", [k substringToIndex:k.length - 5]]];
        if ([k hasSuffix:@"_SUB"]) built |= [code containsString:[NSString stringWithFormat:@"@\"%@\"", [k substringToIndex:k.length - 4]]];
        if (!built) { failures++; printf("FAIL unused string %s\n", k.UTF8String); }
    }
}

int main(void) { @autoreleasepool {
    if (getenv("WITHOUT_AIRDROP")) return testWithoutAirDrop();
    CHECK(HAirDropCanAsk());
    char dir[] = "/tmp/hisnXXXXXX";
    if (!mkdtemp(dir)) return 1;
    root = [@(dir) stringByAppendingString:@"/root"];
    testExceptions();
    testVersionsTable();
    testVersionsAndReport();
    testStore();
    testStates();
    testRequests();
    testSafety();
    testReport();
    testExplanations();
    testAutomaticChecks();
    testLevelLines();
    testSwitches();
    testSetup();
    testIcons();
    testStrings();
    [NSFileManager.defaultManager removeItemAtPath:@(dir) error:nil];
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
} }
