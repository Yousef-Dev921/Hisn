#import "HUtil.h"
#import "../shared/hisn_policy.h"
#import <fcntl.h>
#import <grp.h>
#import <mach-o/dyld.h>
#import <notify.h>
#import <sys/stat.h>
#import <sys/time.h>
#import <unistd.h>

#define LDM_NOTE "WKCaptivePortalModeContainerConfigurationChanged"
static NSString *const kSetByUs = @"native_lockdown_set_by_hisn";

NSString *HDylibPath(NSString *name) {
    for (NSString *d in @[@"/var/jb/usr/lib/TweakInject", @"/var/jb/Library/MobileSubstrate/DynamicLibraries"]) {
        NSString *p = [d stringByAppendingPathComponent:name]; // without the .plist nothing loads it
        if (!access([p stringByAppendingString:@".dylib"].fileSystemRepresentation, R_OK) && !access([p stringByAppendingString:@".plist"].fileSystemRepresentation, R_OK)) return [p stringByAppendingString:@".dylib"];
    }
    return nil;
}
static BOOL HDylibInstalled(NSString *name) { return HDylibPath(name) != nil; }

static BOOL lockScreenMissing(NSDictionary *p) {
    return [p[@"enabled"] isEqual:@"1"] && [p[@"lock.screen"] isEqual:@"1"] && access(H_KILL.fileSystemRepresentation, F_OK) && !HLockScreenIsOff();
}

static BOOL airDropMissing(NSDictionary *p) {
    return [p[@"enabled"] isEqual:@"1"] && [p[@"airdrop.ask"] isEqual:@"1"] && access(H_KILL.fileSystemRepresentation, F_OK) && !HAirDropAsks();
}

HLib HInstalledLibs(void) {
    NSDictionary *p = HCurrentPolicy(NULL);
    return (HDylibInstalled(@"HisnWeb") ? HLibWeb : 0) | (HDylibInstalled(@"HisnMedia") ? HLibMedia : 0) | (HDylibInstalled(@"HisnFix") ? HLibFix : 0) |
        HFunctionsIn(HReadTrusted(@HISN_SYMS_PATH, HISN_SYMS_MAX), HOSVersion()) | (HLockdownMissing(p) ? 0 : HLibLockdown) | (lockScreenMissing(p) ? 0 : HLibLockScreen) |
        (!HAirDropCanAsk() || airDropMissing(p) ? 0 : HLibAirDrop);
}

NSArray<NSString *> *HMediaBundles(void) {
    for (NSString *d in @[@"/var/jb/usr/lib/TweakInject", @"/var/jb/Library/MobileSubstrate/DynamicLibraries"]) {
        id f = HReadPlist([d stringByAppendingString:@"/HisnMedia.plist"])[@"Filter"];
        id b = [f isKindOfClass:NSDictionary.class] ? f[@"Bundles"] : nil;
        if ([b isKindOfClass:NSArray.class]) return b;
    }
    return @[];
}

NSDictionary *HCurrentPolicy(BOOL *valid) {
    NSDictionary *p = HParsePolicy(HReadTrusted(H_POLICY, 8192)); // as the libraries do: a file that others can change counts as none
    if (valid) *valid = p != nil;
    return p ?: HLevelDefaults(1);
}

// ---- Helper that runs as mobile. CoreFoundation is unsafe after fork(), so the child drops
// ---- privileges and re-executes this tool with a hidden command.
enum { LDM_OFF = 0, LDM_ON = 10, LDM_SYSTEM = 11, LDM_OURS = 12, HELPER_FAIL = 1 };

static BOOL isAnswer(int code) { return code == LDM_OFF || code == LDM_ON || code == LDM_SYSTEM || code == LDM_OURS; }

static id globalPref(CFStringRef key) {
    return CFBridgingRelease(CFPreferencesCopyValue(key, kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost));
}
static void setGlobalPref(NSString *key, BOOL on) {
    CFPreferencesSetValue((__bridge CFStringRef)key, on ? kCFBooleanTrue : NULL, kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
}
static BOOL isTrue(id v) { return [v isKindOfClass:NSNumber.class] && [v boolValue]; }
static NSString *const kNewKey = @"WKLockdownModeEnabled", *const kOldKey = @"WKCaptivePortalModeEnabled"; // before iOS 16.4
static NSString *const kKeySet = @"lockdown_key"; // state.plist: which of the two Hisn set
static NSString *lockdownKey(void) { return HVersionCompare(HOSVersion(), @"16.4") == NSOrderedAscending ? kOldKey : kNewKey; }
// Stands next to WebKit's key when Hisn set that one. Everything in /var/jb goes with the jailbreak, but the key stays, and
// after the next installation Hisn must still know that it may clear it.
static NSString *mark(NSString *key) { return [@"com.yousef.hisn.set." stringByAppendingString:key]; }
static int lockdown(NSString *key) { // LDM_SYSTEM: only because Lockdown Mode of the whole device is on
    if (isTrue(globalPref((__bridge CFStringRef)key))) return isTrue(globalPref((__bridge CFStringRef)mark(key))) ? LDM_OURS : LDM_ON;
    return isTrue(globalPref(CFSTR("LDMGlobalEnabled"))) ? LDM_SYSTEM : LDM_OFF;
}

// Policy keys for which the settings file has its own value, which takes priority over the level.
static NSString *stored(NSString *key) { return [key stringByReplacingOccurrencesOfString:@"." withString:@"_"]; }
static NSArray<NSString *> *overridesIn(NSDictionary *settings) {
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *k in HPolicyKeys()) if ([k containsString:@"."] && settings[stored(k)]) [out addObject:k];
    return out;
}

static BOOL writeAsMobile(NSString *path, NSData *d, mode_t mode) {
    char tmp[PATH_MAX];
    if (!d.length || ![[path stringByAppendingString:@".XXXXXX"] getFileSystemRepresentation:tmp maxLength:sizeof tmp]) return NO;
    int fd = mkstemp(tmp);
    if (fd < 0) { HErr(@"cannot write %@: %s", path, strerror(errno)); return NO; }
    BOOL ok = HWriteAll(fd, d) && !fchmod(fd, mode) && !fsync(fd);
    close(fd);
    ok = ok && !rename(tmp, path.fileSystemRepresentation);
    if (!ok) { HErr(@"cannot write %@: %s", path, strerror(errno)); unlink(tmp); }
    return ok;
}

// Same behavior as the Settings page: choosing a level drops the per-feature overrides. The file is written
// directly because Dopamine redirects cfprefsd's copy of this domain to /var/jb/var/mobile.
static BOOL saveLevel(NSInteger level) {
    BOOL broken;
    NSMutableDictionary *s = [HReadSettings(&broken) mutableCopy];
    for (NSString *k in overridesIn(s)) [s removeObjectForKey:stored(k)];
    s[@"level"] = @(level);
    return writeAsMobile(H_PREFS, [NSPropertyListSerialization dataWithPropertyList:s format:NSPropertyListXMLFormat_v1_0 options:0 error:NULL], 0644);
}

int HCmdMobileHelper(NSArray<NSString *> *args) {
    if (getuid() != H_MOBILE || geteuid() != H_MOBILE) { HErr(@"internal helper must run as mobile"); return HELPER_FAIL; }
    NSString *op = args.firstObject;
    NSString *key = args.count == 2 && [@[kNewKey, kOldKey] containsObject:args[1]] ? args[1] : nil;
    if (key && [op isEqual:@"ldm-get"]) return lockdown(key);
    if (key && ([op isEqual:@"ldm-set"] || [op isEqual:@"ldm-clear"])) {
        BOOL on = [op isEqual:@"ldm-set"];
        setGlobalPref(key, on);
        setGlobalPref(mark(key), on);
        if (!CFPreferencesSynchronize(kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)) return HELPER_FAIL;
        if (isTrue(globalPref((__bridge CFStringRef)key)) != on) return HELPER_FAIL;
        notify_post(LDM_NOTE);
        return 0;
    }
    if ([op isEqual:@"airdrop"] && args.count == 2) return HAirDropHelper(args[1]);
    NSString *level = [op isEqual:@"level"] && args.count == 2 ? HNormalizeValue(@"level", args[1]) : nil;
    if (level) return saveLevel(level.integerValue) ? 0 : HELPER_FAIL;
    if ([op isEqual:@"result"] && args.count == 2 && [@[@"verify", @"safety", @"restart"] containsObject:args[1]])
        return writeAsMobile([NSString stringWithFormat:H_RESULT, args[1]], [NSFileHandle.fileHandleWithStandardInput readDataToEndOfFile], 0600) ? 0 : HELPER_FAIL;
    return HELPER_FAIL;
}

int HRunAsMobile(const char *op, const char *arg, int input) {
    char self[PATH_MAX]; uint32_t size = sizeof self;
    if (_NSGetExecutablePath(self, &size)) return -1;
    char *argv[] = {self, "_mobile", (char *)op, (char *)arg, NULL};
    char *envp[] = {"HOME=/var/mobile", "USER=mobile", "LOGNAME=mobile", "PATH=/var/jb/usr/bin:/usr/bin:/bin", NULL};
    gid_t gid = H_MOBILE;
    pid_t pid = fork();
    if (pid < 0) return -1;
    if (pid == 0) {
        if (input >= 0 && dup2(input, STDIN_FILENO) < 0) _exit(127);
        if (setgroups(1, &gid) || setgid(H_MOBILE) || setuid(H_MOBILE)) _exit(127);
        execve(self, argv, envp);
        _exit(127);
    }
    // Mobile can stop this process, so never wait without a limit; and when one did not answer, the next ones get less time.
    static BOOL silent;
    int code = HWaitChild(pid, silent ? 1000 : 5000);
    silent |= code < 0;
    return code;
}

// Root never writes in a folder that mobile controls, so the helper does it. The text goes through an unlinked file and
// not a pipe: a stopped helper could block a pipe for ever.
BOOL HSaveResult(NSString *run, NSData *json) {
    char tmp[PATH_MAX];
    if (![H_ETC @"/.send.XXXXXX" getFileSystemRepresentation:tmp maxLength:sizeof tmp]) return NO;
    int fd = mkstemp(tmp);
    if (fd < 0) { HErr(@"cannot prepare the result: %s", strerror(errno)); return NO; }
    unlink(tmp);
    fcntl(fd, F_SETFD, FD_CLOEXEC);
    BOOL ok = HWriteAll(fd, json) && !lseek(fd, 0, SEEK_SET) && !HRunAsMobile("result", run.UTF8String, fd);
    close(fd);
    if (!ok) HErr(@"the result of \"%@\" could not be saved", run);
    return ok;
}

static BOOL syncNativeLockdown(BOOL want) {
    NSDictionary *saved = HReadPlist(H_STATE);
    NSMutableDictionary *state = [saved ?: @{} mutableCopy];
    BOOL ours = isTrue(state[kSetByUs]);
    NSString *e = nil;
    NSString *key = lockdownKey(), *set = state[kKeySet] ?: kNewKey; // a state file without the name means the new key
    if (!ours) { // look for the mark: this may be a new installation after the jailbreak was removed at level 4
        int found = LDM_OFF;
        for (NSString *k in @[kOldKey, kNewKey]) {
            found = HRunAsMobile("ldm-get", k.UTF8String, -1);
            if (!isAnswer(found)) break;
            if (found == LDM_OURS) { ours = YES; set = k; break; }
        }
        if (!isAnswer(found) && (want || !saved)) { // nothing is saved, so the next run looks again
            HErr(@"cannot read the Lockdown Mode setting for web pages as mobile (code %d)", found);
            return NO;
        }
        if (ours || !saved) {
            state[kSetByUs] = @(ours);
            if (ours) state[kKeySet] = set;
            if (!HWritePlist(H_STATE, state, &e)) { HErr(@"%@", e); return NO; }
        }
    }
    if (ours && (!want || ![set isEqual:key])) { // or iOS was updated to a version with the other key
        // Our key goes away even when iOS Lockdown Mode is on: that mode has its own setting.
        if (HRunAsMobile("ldm-clear", set.UTF8String, -1) != 0) { HErr(@"could not turn off Lockdown Mode for web pages"); return NO; }
        state[kSetByUs] = @NO;
        if (!HWritePlist(H_STATE, state, &e)) { HErr(@"%@", e); return NO; }
        ours = NO;
    }
    if (!want) return YES;
    int cur = HRunAsMobile("ldm-get", key.UTF8String, -1);
    if (!isAnswer(cur)) { HErr(@"cannot read the Lockdown Mode setting for web pages as mobile (code %d)", cur); return NO; }
    if (cur == LDM_ON && !ours) {
        HOut(@"Lockdown Mode for web pages was already on before Hisn. Hisn will not turn it off.");
        return YES;
    }
    if (cur == LDM_OURS && ours) return YES;
    // Under LDM_SYSTEM ours is set too, or level 4 would end when that mode is turned off.
    // Record ownership first, so an interrupted run can still be undone.
    state[kSetByUs] = @YES;
    state[kKeySet] = key;
    if (!HWritePlist(H_STATE, state, &e)) { HErr(@"%@", e); return NO; }
    if (HRunAsMobile("ldm-set", key.UTF8String, -1) == 0) {
        utimes(H_POLICY.fileSystemRepresentation, NULL); // pages that are already open run without it: `verify` compares with this time
        HOut(@"Lockdown Mode for web pages: on (applies to newly opened pages).");
        return YES;
    }
    HErr(@"could not turn on Lockdown Mode for web pages");
    // The helper may have been stopped after it wrote the key. If that cannot be undone, it stays ours for a later run.
    if (HRunAsMobile("ldm-clear", key.UTF8String, -1) == 0) { state[kSetByUs] = @NO; HWritePlist(H_STATE, state, NULL); }
    return NO;
}

static BOOL persistLevel(NSInteger level) {
    char arg[4]; snprintf(arg, sizeof arg, "%ld", (long)level);
    BOOL broken;
    return !HRunAsMobile("level", arg, -1) && [HNormalizeValue(@"level", HReadSettings(&broken)[@"level"]) integerValue] == level;
}

static int applyPolicy(NSInteger forced) {
    int lock = HLockEtc();
    if (lock < 0) return H_FAIL;
    int rc = H_OK;
    // First, so that the kill switch works even when the settings file is unreadable.
    BOOL killed = !access(H_KILL.fileSystemRepresentation, F_OK);
    if (killed && !syncNativeLockdown(NO)) rc = H_FAIL;
    if (killed && !HSyncLockScreen(NO)) rc = H_FAIL;
    if (killed && !HSyncAirDrop(NO)) rc = H_FAIL;
    BOOL broken;
    if (forced) {
        NSDictionary *old = HReadSettings(&broken);
        if (persistLevel(forced)) {
            for (NSString *k in overridesIn(old)) HOut(@"Custom setting %@=%@ was removed; the level default is used.", k, HNormalizeValue(k, old[stored(k)]) ?: @"(not valid)");
        } else {
            HErr(@"level %ld is applied now, but could not be saved to %@; a later apply may go back", (long)forced, H_PREFS);
            rc = H_FAIL;
        }
    }
    NSDictionary *prefs = HReadSettings(&broken);
    if (broken) {
        HErr(@"%@ is unreadable; keeping the current policy", H_PREFS);
        if (!forced) { close(lock); return H_FAIL; }
    }
    NSMutableArray *warn = [NSMutableArray array];
    NSDictionary *p = HBuildPolicy(prefs, forced, warn);
    for (NSString *w in warn) HErr(@"%@", w);
    NSMutableDictionary *used = [p mutableCopy];
    BOOL want = [p[@"enabled"] isEqual:@"1"] && [p[@"web.native_lockdown"] isEqual:@"1"] && HHasLockdown(HOSVersion());
    if (!killed && !syncNativeLockdown(want)) {
        rc = H_FAIL;
        if (want) { // the policy must not claim what is not active
            used[@"web.native_lockdown"] = @"0";
            HErr(@"level %@ is NOT complete: web pages are not in Lockdown Mode. Try again: hisnctl apply", p[@"level"]);
        }
    }
    BOOL wantLock = [p[@"enabled"] isEqual:@"1"] && [p[@"lock.screen"] isEqual:@"1"];
    if (!killed && !HSyncLockScreen(wantLock)) {
        rc = H_FAIL;
        if (wantLock) {
            used[@"lock.screen"] = @"0";
            HErr(@"level %@ is NOT complete: Siri or Today View still works while the device is locked. Try again: hisnctl apply", p[@"level"]);
        }
    }
    BOOL wantAsk = [p[@"enabled"] isEqual:@"1"] && [p[@"airdrop.ask"] isEqual:@"1"];
    if ([p[@"level"] integerValue] > 1 && !HAirDropCanAsk()) HOut(@"AirDrop on this iOS version has no setting to ask before every file. Everything else is applied."); // trying again would not help
    if (!killed && !HSyncAirDrop(wantAsk)) {
        rc = H_FAIL;
        if (wantAsk) {
            used[@"airdrop.ask"] = @"0";
            HErr(@"level %@ is NOT complete: AirDrop still accepts files from your own devices without asking. Try again: hisnctl apply", p[@"level"]);
        }
    }
    NSData *data = [HSerializePolicy(used) dataUsingEncoding:NSASCIIStringEncoding];
    NSString *e = nil;
    if (!data || data.length > 8192) { HErr(@"policy is too large"); close(lock); return H_FAIL; }
    if (![data isEqual:HReadTrusted(H_POLICY, 8192)] && !HWriteAtomic(H_POLICY, data, &e)) { HErr(@"%@", e); close(lock); return H_FAIL; }
    struct stat st; // written while the clock was ahead: `guard` and `verify` compare with this time
    if (!stat(H_POLICY.fileSystemRepresentation, &st) && st.st_mtimespec.tv_sec > time(NULL)) utimes(H_POLICY.fileSystemRepresentation, NULL);
    HOut(@"Policy written: level %@%@%@.", p[@"level"], [p[@"enabled"] isEqual:@"1"] ? @"" : @", turned off in Settings", killed ? @", kill switch is on" : @"");
    NSDictionary *def = HLevelDefaults([p[@"level"] integerValue]);
    for (NSString *k in HPolicyKeys()) if (![p[k] isEqual:def[k]]) HOut(@"  custom: %@=%@ (level default: %@)", k, p[k], [def[k] length] ? def[k] : @"empty");
    HOut(@"Open apps keep their old settings until they are reopened.");
    close(lock);
    return rc;
}

int HCmdApply(NSInteger forced) {
    if (!HNeedRoot()) return H_FAIL;
    if (!HJBRoot()) { HErr(@"/var/jb is missing; is the device jailbroken now?"); return H_FAIL; }
    int rc;
    for (int i = 0; ; i++) {
        struct stat before = {0}, after = {0};
        lstat(H_PREFS.fileSystemRepresentation, &before);
        rc = applyPolicy(i ? 0 : forced);
        HUpdateSymbols(); // without the lock, because it may take long; also after an error, or the old policy would not work
        lstat(H_PREFS.fileSystemRepresentation, &after);
        // launchd may not start this again for a change that came while it was running.
        if (forced || i == 3 || (before.st_ino == after.st_ino && !memcmp(&before.st_mtimespec, &after.st_mtimespec, sizeof before.st_mtimespec))) return rc;
    }
}

int HCmdSwitch(BOOL disable) {
    if (!HNeedRoot()) return H_FAIL;
    const char *k = H_KILL.fileSystemRepresentation;
    NSString *e = nil;
    if (disable && !HWriteAtomic(H_KILL, NSData.data, &e)) { HErr(@"%@", e); return H_FAIL; }
    if (!disable && unlink(k) && errno != ENOENT) { HErr(@"cannot remove %@: %s", H_KILL, strerror(errno)); return H_FAIL; }
    if (!disable) utimes(H_POLICY.fileSystemRepresentation, NULL); // `guard` ignores crashes from before this moment
    HOut(disable ? @"Kill switch is on: Hisn is not active in newly started processes." : @"Kill switch is off.");
    return HCmdApply(0); // also lifts or restores WebKit's lockdown preference
}

int HCmdCleanup(void) {
    if (!HNeedRoot()) return H_FAIL;
    int lock = HLockEtc();
    if (lock < 0) return H_FAIL;
    BOOL lockdown = syncNativeLockdown(NO), lockScreen = HSyncLockScreen(NO), ok = HSyncAirDrop(NO) && lockScreen && lockdown;
    if (ok) {
        unlink(H_STATE.fileSystemRepresentation); // the package scripts keep it when this failed, so a later version can finish
        HOut(@"Hisn no longer controls Lockdown Mode for web pages, the Lock Screen and AirDrop.");
    }
    close(lock);
    return ok ? H_OK : H_FAIL;
}

NSString *HSafeModeMarker(void) {
    for (NSString *p in @[@"/var/jb/basebin/.safe_mode", @"/var/mobile/.eksafemode"]) {
        struct stat st;
        if (!lstat(p.fileSystemRepresentation, &st)) return p;
    }
    return nil;
}

static NSString *killReason(void) {
    NSData *d = HReadFile(H_KILL, 1024, NULL);
    NSString *s = d.length ? [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding] : nil;
    return [s stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet] ?: @"";
}

static HSupport *support(void) { return HSupportOf(HReadJSON(H_DEVICES, NULL), HOSVersion(), HBuild(), HModel(), HProcessor(), @HISN_VERSION); }

BOOL HLockdownMissing(NSDictionary *p) {
    if (![p[@"enabled"] isEqual:@"1"] || ![p[@"web.native_lockdown"] isEqual:@"1"] || !HHasLockdown(HOSVersion()) || !access(H_KILL.fileSystemRepresentation, F_OK)) return NO;
    int now = geteuid() == H_MOBILE ? lockdown(lockdownKey()) : HRunAsMobile("ldm-get", lockdownKey().UTF8String, -1);
    return now == LDM_OFF || !isAnswer(now);
}
NSArray<NSString *> *HNotApplied(void) {
    BOOL valid, broken;
    NSDictionary *p = HCurrentPolicy(&valid), *want = HBuildPolicy(HReadSettings(&broken), 0, nil);
    if (!valid || broken) return @[@"policy"];
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *k in HPolicyKeys())
        if (![want[k] isEqual:p[k]] || ([k isEqual:@"web.native_lockdown"] && HLockdownMissing(p)) || ([k isEqual:@"lock.screen"] && lockScreenMissing(p)) || ([k isEqual:@"airdrop.ask"] && airDropMissing(p))) [out addObject:k];
    return out;
}

int HCmdStatus(BOOL json) {
    BOOL valid, killed = !access(H_KILL.fileSystemRepresentation, F_OK);
    NSDictionary *p = HCurrentPolicy(&valid);
    BOOL web = HDylibInstalled(@"HisnWeb"), media = HDylibInstalled(@"HisnMedia"), fix = HDylibInstalled(@"HisnFix"), applied = !HNotApplied().count; // if not, launchd did not run `apply`, or `apply` failed
    NSString *safe = HSafeModeMarker(), *why = killReason();
    if (json) {
        NSDictionary *db = HReadJSON(H_DB, NULL);
        id made = db[@"generated"], cves = db[@"cves"];
        HPrintJSON(@{@"version": @HISN_VERSION, @"kill_switch": @(killed), @"safe_mode": safe ? @YES : @NO, @"safe_mode_marker": safe ?: @"", @"policy_file_valid": @(valid), @"policy": p,
                     @"dylibs": @{@"HisnWeb": @(web), @"HisnMedia": @(media), @"HisnFix": @(fix)}, @"ios": HOSVersion(), @"model": HModel(),
                     @"tested": support().confirmed ? @YES : @NO, @"applied": applied ? @YES : @NO, @"kill_reason": !killed ? @"" : [why hasPrefix:@"automatic:"] ? @"automatic" : @"manual",
                     @"database": @{@"generated": [made isKindOfClass:NSString.class] ? made : @"", @"entries": @([cves isKindOfClass:NSArray.class] ? [cves count] : 0)},
                     @"native_lockdown_set_by_hisn": @(isTrue(HReadPlist(H_STATE)[kSetByUs]))});
        return H_OK;
    }
    HOut(@"Hisn %s on %@, iOS %@", HISN_VERSION, HModel(), HOSVersion());
    HOut(@"iOS %@ %@: %@", HOSVersion(), HProcessor(), HSupportText(support()));
    HOut(@"Kill switch: %@", killed ? [NSString stringWithFormat:@"ON, %@ exists (nothing is active). %@", H_KILL, why] : @"off");
    HOut(@"Safe mode: %@", safe ? [safe stringByAppendingString:@" exists, so Hisn is not loaded"] : @"off");
    HOut(@"Policy: %@", valid ? H_POLICY : @"missing or invalid; built-in level 1 defaults are used");
    if (valid && !applied) HOut(@"  NOT up to date with your settings. Run as root: hisnctl apply");
    for (NSString *k in HPolicyKeys()) HOut(@"  %@=%@", k, p[k]);
    HOut(@"HisnWeb.dylib: %@", web ? @"installed" : @"not installed");
    HOut(@"HisnMedia.dylib: %@", media ? @"installed" : @"not installed");
    HOut(@"HisnFix.dylib: %@", fix ? @"installed" : @"not installed");
    return H_OK;
}
