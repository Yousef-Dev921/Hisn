#import "HUtil.h"
#import "HRemote.h"
#import "../shared/hisn_fixes.h"
#import "../shared/hisn_symcache.h"
#import <mach-o/loader.h>
#import <signal.h>
#import <sys/stat.h>
#import <sys/sysctl.h>
#import <unistd.h>

// Hisn's dylibs keep short texts in their data segments that say what they did: hisn_web_state (HISNWEB1:),
// hisn_media_state (HISNMED1:), hisn_image_state (HISNIMG1:) and hisn_fix_state (HISNFIX1:).
enum { STATE_LEN = HISN_FIX_STATE }; // the longest of them

static NSString *stateIn(task_t task, uint64_t load, const char *magic) {
    size_t mlen = strlen(magic);
    struct mach_header_64 h;
    if (!HRemoteRead(task, load, &h, sizeof h) || h.magic != MH_MAGIC_64 || h.sizeofcmds > 64 * 1024) return nil;
    NSMutableData *cmds = [NSMutableData dataWithLength:h.sizeofcmds];
    if (!HRemoteRead(task, load + sizeof h, cmds.mutableBytes, cmds.length)) return nil;
    uint64_t text = 0; BOOL haveText = NO;
    for (int pass = 0; pass < 2; pass++) {
        size_t off = 0;
        for (uint32_t i = 0; i < h.ncmds && off + sizeof(struct load_command) <= cmds.length; i++) {
            const struct load_command *lc = (const void *)((const char *)cmds.bytes + off);
            if (lc->cmdsize < sizeof *lc || lc->cmdsize > cmds.length - off) return nil;
            if (lc->cmd == LC_SEGMENT_64 && lc->cmdsize >= sizeof(struct segment_command_64)) {
                const struct segment_command_64 *sg = (const void *)lc;
                if (!pass) { if (!strncmp(sg->segname, "__TEXT", 16)) { text = sg->vmaddr; haveText = YES; } }
                else if (!strncmp(sg->segname, "__DATA", 6) && sg->vmsize && sg->vmsize <= 4 << 20) {
                    NSMutableData *d = [NSMutableData dataWithLength:(NSUInteger)sg->vmsize];
                    if (HRemoteRead(task, load + (sg->vmaddr - text), d.mutableBytes, d.length)) {
                        const char *p = memmem(d.bytes, d.length, magic, mlen);
                        if (p) {
                            size_t left = d.length - (size_t)(p - (const char *)d.bytes) - mlen;
                            p += mlen;
                            size_t len = strnlen(p, MIN(left, (size_t)STATE_LEN));
                            for (size_t k = 0; k < len; k++) if (p[k] < 0x20 || p[k] > 0x7e) return nil; // another process wrote it, and a root terminal shows it
                            return [[NSString alloc] initWithBytes:p length:len encoding:NSASCIIStringEncoding];
                        }
                    }
                }
            }
            off += lc->cmdsize;
        }
        if (!haveText) return nil;
    }
    return nil;
}

static BOOL startedBefore(pid_t pid, struct timespec t) {
    struct kinfo_proc k; size_t len = sizeof k;
    int mib[] = {CTL_KERN, KERN_PROC, KERN_PROC_PID, pid};
    if (!t.tv_sec || t.tv_sec > time(NULL)) return NO; // still to come: the clock was ahead
    if (sysctl(mib, 4, &k, &len, NULL, 0) || len < sizeof k) return YES;
    struct timeval a = k.kp_proc.p_starttime;
    return a.tv_sec != t.tv_sec ? a.tv_sec < t.tv_sec : a.tv_usec <= t.tv_nsec / 1000;
}

// Not for a time that is unknown or still to come: then nothing is known.
static BOOL startedAfter(pid_t pid, struct timespec t) { return t.tv_sec && t.tv_sec <= time(NULL) && !startedBefore(pid, t); }

// policy.conf is rewritten only when its content changes.
static struct timespec policyTime(void) {
    struct stat st;
    return stat(H_POLICY.fileSystemRepresentation, &st) ? (struct timespec){0} : st.st_mtimespec;
}

static struct timespec installTime(void) { // the time inside the package is older, so not st_mtimespec
    struct stat st;
    NSString *p = HDylibPath(@"HisnFix");
    return !p || stat(p.fileSystemRepresentation, &st) ? (struct timespec){0} : st.st_ctimespec;
}

static NSString *mediaBundleOf(NSString *path, NSArray<NSString *> *bundles) {
    NSData *d = HReadFile([path.stringByDeletingLastPathComponent stringByAppendingPathComponent:@"Info.plist"], 4 << 20, NULL);
    id info = d ? [NSPropertyListSerialization propertyListWithData:d options:0 format:NULL error:NULL] : nil;
    id bid = [info isKindOfClass:NSDictionary.class] ? info[@"CFBundleIdentifier"] : nil;
    for (NSString *b in bundles) // agents outside an app folder are matched by their own name
        if ([b isEqual:bid] || [[b componentsSeparatedByString:@"."].lastObject isEqual:path.lastPathComponent]) return b;
    return nil;
}

// What one process has loaded, as far as it matters here.
typedef struct { uint64_t own, fix; BOOL readable, tls, hook, tweaks; } Loaded;
static Loaded look(task_t task, NSString *own) {
    NSUInteger unreadable = 0;
    NSArray *images = HRemoteImages(task, &unreadable);
    NSString *jb = [HJBRoot() stringByAppendingString:@"/"];
    Loaded l = {.readable = images != nil};
    for (NSDictionary *i in images) {
        NSString *p = i[@"path"], *name = p.lastPathComponent;
        uint64_t load = [i[@"load"] unsignedLongLongValue];
        if (own && [name isEqual:own]) l.own = load;
        if ([name isEqual:@"HisnFix.dylib"]) l.fix = load;
        if ([p hasSuffix:@"/usr/lib/libboringssl.dylib"]) l.tls = YES;
        NSString *rel = jb && [p hasPrefix:jb] ? [p substringFromIndex:jb.length] : [p hasPrefix:@"/var/jb/"] ? [p substringFromIndex:8] : nil;
        if ([name isEqual:@"systemhook.dylib"]) l.hook = YES;
        else if (rel && ![rel hasPrefix:@"basebin/"]) l.tweaks = YES;
    }
    return l;
}

static NSString *problemNames(NSArray *problems) {
    NSDictionary *names = @{@"policy": @"reading the policy file", @"features": @"turning web features off", @"extras": @"turning rarely used web features off", @"shared": @"turning shared workers off", @"fonts": @"the block on web fonts", @"pdf": @"the block of PDF images",
                            @"iokit": @"the IOKit block", @"xslt": @"the XSLT block", @"types": @"the image allow-list", @"hooks": @"the image checks", @"msg": @"the checks of iMessage previews", @"lockdown": @"Lockdown Mode for web pages"};
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *p in problems) [out addObject:names[p] ?: p];
    return [out componentsJoinedByString:@", "];
}

static const struct { __unsafe_unretained NSString *name, *key, *cve, *since, *fixed, *program; } kFixes[] = {
#define X(id, name, key, mitigation, first, cve, since, fixed, program) {@name, @key, @cve, @since, @fixed, @program},
    HISN_FIX_LIST(X)
#undef X
};

// What the report says about the device itself. Only fixed words and numbers.
static NSString *jailbreak(void) {
    NSData *d = HReadTrusted(@"/var/jb/basebin/.version", 32);
    NSString *v = d ? [[[NSString alloc] initWithData:d encoding:NSASCIIStringEncoding] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet] : nil;
    return v.length && [v rangeOfCharacterFromSet:[NSCharacterSet characterSetWithCharactersInString:@"0123456789."].invertedSet].location == NSNotFound ? [@"Dopamine=" stringByAppendingString:v] : @"other";
}

static NSString *stateWord(BOOL safe, BOOL killed, BOOL on) {
    if (safe) return @"safe-mode";
    if (!killed) return on ? @"on" : @"off";
    NSData *d = HReadTrusted(H_KILL, 1024);
    NSArray *why = [d ? [[NSString alloc] initWithData:d encoding:NSASCIIStringEncoding] : @"" componentsSeparatedByString:@"\n"];
    if (![why[0] hasPrefix:@"automatic:"]) return @"disabled";
    return why.count > 1 && [why[1] hasPrefix:@"Hisn"] ? [@"stopped " stringByAppendingString:HPlain(why[1])] : @"stopped"; // by the crash guard
}

static NSArray *missingFunctions(void) {
    NSData *d = HReadTrusted(@HISN_SYMS_PATH, HISN_SYMS_MAX);
    NSString *have = d ? [[NSString alloc] initWithData:d encoding:NSASCIIStringEncoding] : @"";
    NSMutableArray *out = [NSMutableArray array];
    for (int i = 0; i < HISN_SYM_COUNT; i++) if (![have containsString:@(hisn_sym_name((hisn_sym)i))]) [out addObject:@(hisn_sym_name((hisn_sym)i))];
    return out;
}

NSDictionary *HVerify(void) {
    NSDictionary *p = HCurrentPolicy(NULL), *procs = HProcesses();
    BOOL safe = HSafeModeMarker() != nil, killed = !access(H_KILL.fileSystemRepresentation, F_OK), on = !killed && [p[@"enabled"] isEqual:@"1"];
    BOOL file = !access(H_POLICY.fileSystemRepresentation, F_OK), wantFix = NO;
    NSArray *notApplied = HNotApplied();
    BOOL applied = !notApplied.count, noLockdown = !applied && HLockdownMissing(p); // HNotApplied has already looked
    struct { BOOL want; NSUInteger covered, waiting, failed, refused, old, without; } fix[HISN_FIX_COUNT] = {0};
    for (int i = 0; i < HISN_FIX_COUNT; i++) wantFix |= fix[i].want = on && [p[kFixes[i].key] isEqual:@"1"] && hisn_fix_needed(kFixes[i].since.UTF8String, kFixes[i].fixed.UTF8String, HOSVersion().UTF8String);
    NSArray *bundles = HMediaBundles(), *excluded = [p[@"exclude"] componentsSeparatedByString:@","];
    NSDictionary *texts = @{@"active": @"active, current settings", @"off": @"off, as set", @"outdated": @"running with old settings, reopen it",
                            @"partial": @"partially active, this did not work: ", @"not_loaded": @"Hisn is NOT loaded",
                            @"not_started": @"not opened yet: preloaded by iOS, or tweak injection is disabled for it",
                            @"hidden": @"running with old settings; belongs to a system app and ends together with it",
                            @"unknown": @"could not be inspected", @"native_lockdown": @"WebKit's own lockdown process; HisnWeb is not loaded in it",
                            @"rwx": @"JIT is set to off, but RWX memory was found",
                            @"rwx_unknown": @"active, current settings; its memory could not be checked for RWX pages"};
    NSMutableArray *rows = [NSMutableArray array], *old = [NSMutableArray array]; // old: a new start would help
    struct timespec changed = policyTime(), installed = installTime();
    NSMutableSet *uncovered = [NSMutableSet set], *services = [NSMutableSet set]; // services: only a userspace reboot gives them the current settings
    NSArray *network = @[@"nsurlsessiond", @"apsd"]; // the downloads and push messages of all apps; other services may never load tweaks
    NSMutableSet *bare = [NSMutableSet set]; // those of them without HisnFix although they started after it was there
    NSUInteger bad = 0, checked = 0, failed = 0, unreadable = 0;
    for (NSNumber *pid in [procs.allKeys sortedArrayUsingSelector:@selector(compare:)]) @autoreleasepool {
        NSString *path = procs[pid], *name = path.lastPathComponent;
        BOOL web = [name hasPrefix:@"com.apple.WebKit.WebContent"];
        NSString *bundle = web ? nil : mediaBundleOf(path, bundles);
        BOOL listed = web || bundle;
        if (!listed && !wantFix && !installed.tv_sec) continue;
        task_t task = HRemoteOpen(pid.intValue);
        Loaded l = look(task, web ? @"HisnWeb.dylib" : bundle ? @"HisnMedia.dylib" : nil);
        BOOL asleep = l.hook && !l.tweaks; // the jailbreak is there, but its tweaks are not loaded
        if (wantFix && !l.readable && (!kill(pid.intValue, 0) || errno != ESRCH)) unreadable++;
        BOOL before = startedBefore(pid.intValue, installed), stale = NO; // stale: a new start would change which patches are active
        NSDictionary *v = l.fix ? HStateParts(stateIn(task, l.fix, "HISNFIX1:")) : nil;
        for (int i = 0; i < HISN_FIX_COUNT; i++) {
            NSArray *f = [v[kFixes[i].name] componentsSeparatedByString:@","]; // state, refused items; missing where the fix has nothing to do
            BOOL off = [f[0] isEqual:@"0"], missing = !f && l.readable && fix[i].want && before && [name isEqual:kFixes[i].program];
            // Started after the installation, but something keeps tweaks out of the only vulnerable process.
            if (!l.fix && !before && l.readable && fix[i].want && [name isEqual:kFixes[i].program]) { fix[i].without++; failed++; }
            if (missing || (f && off == fix[i].want)) { fix[i].old++; stale = YES; } // started before the installation, or with the other setting
            if (!f || off || !fix[i].want) continue;
            if ([f[0] isEqual:@"1"]) fix[i].covered++;
            else if ([f[0] isEqual:@"wait"]) fix[i].waiting++;
            else { fix[i].failed++; failed++; }
            if (f.count > 1) fix[i].refused += (NSUInteger)MAX([f[1] integerValue], 0);
        }
        if (wantFix && !l.fix && l.tls && !asleep) {
            [uncovered addObject:name];
            stale |= before && (HIsApp(path) || [network containsObject:name]);
        }
        // Also with all tweaks kept out (asleep): a service is not preloaded like an app.
        if (wantFix && !l.fix && l.tls && !before && [network containsObject:name]) [bare addObject:name];
        if (stale && (HIsApp(path) || [name hasPrefix:@"com.apple.WebKit."])) [old addObject:pid]; // WebKit's helpers end with their app
        else if (stale && !listed && ![path.stringByDeletingLastPathComponent.pathExtension isEqual:@"appex"]) [services addObject:name];
        if (!listed) { HRemoteClose(task); continue; }

        BOOL want = on && !(bundle && [excluded containsObject:bundle]); // web pages cannot be excluded
        NSString *state = l.own ? stateIn(task, l.own, web ? "HISNWEB1:" : "HISNMED1:") : nil, *rejected = l.own ? stateIn(task, l.own, "HISNIMG1:") : nil, *result;
        int rwx = web && want && [p[@"web.jit"] isEqual:@"off"] ? HRemoteWritableCode(task) : -2; // -2: not relevant
        HRemoteClose(task);
        if (!l.readable || (l.own && !state)) { // iMessage's preview service ends right after its work
            usleep(150000);
            if (kill(pid.intValue, 0) && errno == ESRCH) continue;
        }
        NSArray *problems = @[];
        BOOL mismatch = NO; // other settings although it started after they were written: Hisn reads this iOS wrongly
        if (!l.readable || (l.own && !state)) result = @"unknown";
        else if (!l.own) result = web && [name hasSuffix:@".CaptivePortal"] ? @"native_lockdown" : !want ? @"off" : asleep ? @"not_started" : before ? @"outdated" : @"not_loaded";
        else {
            // Without policy.conf the built-in defaults are the policy, and "default" is right.
            NSString *s = file ? state : [state stringByReplacingOccurrencesOfString:@"policy=default" withString:@"policy=file"];
            if (!HHasLockdown(HOSVersion())) s = [s stringByReplacingOccurrencesOfString:@"shared=UNAVAILABLE" withString:@"shared=off"]; // iOS 15 has no shared workers
            result = HStateProblem(p, s, HOSVersion(), web, want) ?: (want ? @"active" : @"off");
            mismatch = want && [result isEqual:@"outdated"] && HStateParts(s)[@"types"] && startedAfter(pid.intValue, changed) && startedAfter(pid.intValue, installed);
            // The text does not name every setting, so a start before the last change also counts as old.
            if (want && startedBefore(pid.intValue, changed)) result = @"outdated";
            if ([result isEqual:@"partial"]) problems = HStateFailures(p, s, web);
            if (web && noLockdown && [@[@"active", @"partial"] containsObject:result]) { result = @"partial"; problems = [problems arrayByAddingObject:@"lockdown"]; }
        }
        if ([result isEqual:@"active"] && rwx > 0) result = @"rwx";
        if ([result isEqual:@"active"] && rwx == -1) result = @"rwx_unknown";
        if (![result isEqual:@"not_started"]) checked++;
        if (![@[@"active", @"off", @"native_lockdown", @"not_started"] containsObject:result]) bad++;
        NSMutableDictionary *r = [@{@"pid": pid, @"process": name, @"bundle": bundle ?: @"", @"kind": web ? @"web" : @"app", @"result": result, @"state": state ?: @"", @"problems": problems,
                                    @"rejected_images": @(rejected.integerValue), @"text": [texts[result] stringByAppendingString:problemNames(problems)]} mutableCopy];
        if (rwx >= 0) r[@"writable_code_regions"] = @(rwx);
        if (mismatch) r[@"mismatch"] = @YES;
        [rows addObject:r];
        // Not loaded although Hisn was there at the start: something keeps tweaks out of this app, and a new start changes nothing.
        if ([result isEqual:@"outdated"] && ![old containsObject:pid]) [old addObject:pid];
    }
    NSMutableSet *hidden = [NSMutableSet set];
    NSArray *oldApps = HOldApps(old, procs, hidden);
    for (NSMutableDictionary *r in rows) if ([hidden containsObject:r[@"pid"]] && [r[@"result"] isEqual:@"outdated"]) { // the user cannot close it
        r[@"result"] = @"hidden"; r[@"text"] = texts[@"hidden"];
        bad--;
    }
    NSMutableArray *fixes = [NSMutableArray array];
    for (int i = 0; i < HISN_FIX_COUNT; i++)
        [fixes addObject:@{@"key": kFixes[i].key, @"cve": kFixes[i].cve, @"on": fix[i].want ? @YES : @NO, @"covered": @(fix[i].covered), @"waiting": @(fix[i].waiting),
                           @"failed": @(fix[i].failed), @"refused": @(fix[i].refused), @"old": @(fix[i].old), @"without": @(fix[i].without)}];
    // An iOS without AirDrop's switch is not an error on this device, but the project wants to know which one it is.
    NSArray *unapplied = [p[@"level"] integerValue] > 1 && !HAirDropCanAsk() ? [notApplied arrayByAddingObject:@"airdrop.ask"] : notApplied;
    NSArray *report = HReportLines(@{@"hisn": @HISN_VERSION, @"os": HOSVersion(), @"build": HBuild(), @"model": HModel(), @"cpu": HProcessor(), @"jailbreak": jailbreak(), @"state": stateWord(safe, killed, on), @"policy": p,
                                     @"installed": @(HInstalledLibs()), @"missing": missingFunctions(), @"fixes": fixes, @"rows": rows, @"unapplied": unapplied, @"services": @(services.count),
                                     @"bare": [bare.allObjects sortedArrayUsingSelector:@selector(compare:)]});
    return @{@"report": report, @"processes": rows, @"old_apps": oldApps, @"reboot_for": [services.allObjects sortedArrayUsingSelector:@selector(compare:)], @"checked": @(checked), @"problems": @(bad + failed), @"applied": applied ? @YES : @NO, @"policy_active": on ? @YES : @NO, @"safe_mode": safe ? @YES : @NO, @"kill_switch": killed ? @YES : @NO,
             @"fixes": fixes, @"fix_unreadable": @(unreadable), @"fix_not_covered": [uncovered.allObjects sortedArrayUsingSelector:@selector(compare:)]};
}

int HCmdReport(void) {
    if (!HNeedRoot()) return H_FAIL;
    HOut(@"%@", [[HVerify()[@"report"] arrayByAddingObject:H_REPORT_END] componentsJoinedByString:@"\n"]);
    return H_OK;
}

int HCmdVerify(BOOL json) {
    if (!HNeedRoot()) return H_FAIL;
    NSDictionary *v = HVerify();
    BOOL killed = [v[@"kill_switch"] boolValue], safe = [v[@"safe_mode"] boolValue], checked = [v[@"checked"] boolValue], applied = [v[@"applied"] boolValue];
    // Nothing checked is not a success, and neither is a service that still runs without its patch.
    int rc = killed || safe || !applied || [v[@"problems"] boolValue] || [v[@"reboot_for"] count] ? H_FINDINGS : checked ? H_OK : H_FAIL;
    if (json) { HPrintJSON(v); return rc; }
    if (safe) HOut(@"Safe mode is on (%@): Hisn is not loaded.", HSafeModeMarker());
    if (killed) HOut(@"The kill switch is on: Hisn is not active. Turn Hisn back on with: hisnctl enable");
    else if (![v[@"policy_active"] boolValue]) HOut(@"Hisn is turned off in Settings.");
    if (!applied) HOut(@"Some settings are not applied yet. Run as root: hisnctl apply");
    for (NSDictionary *r in v[@"processes"]) {
        HOut(@"%@ (pid %@): %@", HPlain(r[@"process"]), r[@"pid"], r[@"text"]);
        if (![r[@"state"] length]) continue;
        NSString *own = [HStateParts(r[@"state"])[@"types"] isEqual:@"2"] ? @"; image allow-list left to iOS" : @"";
        HOut(@"    %@%@; rejected images: %@%@", r[@"state"], own, r[@"rejected_images"],
             r[@"writable_code_regions"] ? [NSString stringWithFormat:@"; writable code regions: %@", r[@"writable_code_regions"]] : @"");
    }
    if (!checked) HErr(@"no web page or message app is running; open one and try again");
    if ([v[@"reboot_for"] count]) HOut(@"Userspace reboot required. These services run without a patch or with old settings: %@", HPlainList(v[@"reboot_for"]));
    if (![v[@"policy_active"] boolValue]) return rc;
    BOOL any = NO;
    HOut(@"Patches:");
    for (NSDictionary *f in v[@"fixes"]) {
        NSString *what = [f[@"cve"] length] ? [NSString stringWithFormat:@"%@ (%@)", f[@"key"], f[@"cve"]] : f[@"key"];
        any |= [f[@"on"] boolValue];
        if ([f[@"on"] boolValue]) {
            NSMutableArray *t = [NSMutableArray array];
            for (NSArray *p in @[@[@"covered", @"active in %@"], @[@"waiting", @"library not loaded yet in %@"], @[@"failed", @"FAILED in %@"], @[@"without", @"NOT active in %@ that should have it: HisnFix is not loaded there"], @[@"old", @"%@ not restarted yet"], @[@"refused", @"rejected so far: %@"]])
                if ([f[p[0]] intValue]) [t addObject:[p[1] stringByReplacingOccurrencesOfString:@"%@" withString:[f[p[0]] stringValue]]];
            HOut(@"  %@: %@", what, t.count ? [t componentsJoinedByString:@", "] : @"no running process needs it");
        } else HOut(@"  %@: %@", what, [HCurrentPolicy(NULL)[f[@"key"]] isEqual:@"1"] ? @"not needed on this iOS version" : @"off, as set");
    }
    if (!any) return rc;
    NSArray *no = v[@"fix_not_covered"];
    NSString *names = !no.count ? @"" : [NSString stringWithFormat:@": %@%@", HPlainList([no subarrayWithRange:NSMakeRange(0, MIN(no.count, 5u))]), no.count > 5 ? @" ... (all: --json)" : @""];
    if (no.count) HOut(@"  Processes without the patches (%lu)%@. Each one started before Hisn was installed (reboot userspace), or has tweak injection disabled.", (unsigned long)no.count, names);
    if ([v[@"fix_unreadable"] intValue]) HOut(@"  Processes that could not be inspected: %@.", v[@"fix_unreadable"]);
    return rc;
}
