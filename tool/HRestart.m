#import "HUtil.h"
#import <errno.h>
#import <signal.h>
#import <unistd.h>

// An app reads the settings when it starts, so one that was open before a change keeps the old ones. `restart` ends such
// apps, but only while they are paused in the background: iOS ends paused apps itself whenever it needs memory, and they
// start again when they are opened or get a message. An app on the screen, one that plays sound, a call or a download is
// not paused, so it is left alone and named instead.

// The kernel's own list for that decision (xnu, bsd/sys/kern_memorystatus.h). Not in the SDK.
extern int memorystatus_control(uint32_t command, int32_t pid, uint32_t flags, void *buffer, size_t size);
extern int proc_pidinfo(int pid, int flavor, uint64_t arg, void *buffer, int size);
extern int proc_listpids(uint32_t type, uint32_t info, void *buffer, int size);
enum { GET_PRIORITY_LIST = 1, COALITION_INFO = 20, CHILDREN_OF = 6 };
enum { SUSPENDED = 1, MAY_EXIT_IDLE = 0x10, BUSY = 0x20, HELD = 0x40 }; // bits of `state`
typedef struct { int32_t pid, priority; uint64_t user_data; int32_t limit; uint32_t state; } Entry;

// pid: state; nil when iOS does not say.
static NSDictionary<NSNumber *, NSNumber *> *states(void) {
    int size = memorystatus_control(GET_PRIORITY_LIST, 0, 0, NULL, 0);
    if (size <= 0) return nil;
    NSMutableData *d = [NSMutableData dataWithLength:(NSUInteger)size + 64 * sizeof(Entry)]; // programs may start meanwhile
    size = memorystatus_control(GET_PRIORITY_LIST, 0, 0, d.mutableBytes, d.length);
    if (size <= 0 || (size_t)size > d.length || (size_t)size % sizeof(Entry)) return nil; // another form than we know: touch nothing
    NSMutableDictionary *s = [NSMutableDictionary dictionary];
    const Entry *e = d.bytes;
    for (size_t i = 0; i < (size_t)size / sizeof *e; i++) {
        if (s[@(e[i].pid)]) return nil;
        s[@(e[i].pid)] = @(e[i].state);
    }
    NSNumber *own = s[@(getpid())]; // this program runs right now; a list that says something else has another form too
    return own && !(own.unsignedIntValue & SUSPENDED) ? s : nil;
}

// The main program of an app, not an extension and no service. iOS keeps services like imagent.app in /System/Library.
BOOL HIsApp(NSString *path) {
    return [path.stringByDeletingLastPathComponent.pathExtension isEqual:@"app"] && ![path hasPrefix:@"/System/Library/"];
}

// Apps are paused as a whole. A small service says itself that it has nothing to do and may be ended at any time.
static BOOL mayEnd(NSNumber *state, BOOL app) {
    unsigned s = state.unsignedIntValue;
    return (s & SUSPENDED) || (!app && (s & MAY_EXIT_IDLE) && !(s & (BUSY | HELD)));
}

// An app and the web processes that work for it have the same number here; 0: unknown.
static uint64_t familyOf(pid_t pid) {
    uint64_t c[8] = {0};
    return proc_pidinfo(pid, COALITION_INFO, 0, c, 40) == 40 ? c[0] : 0;
}

// A package manager can be paused while the installation that it has started goes on; ending it would break that.
static BOOL hasChildren(pid_t pid) {
    int found[64];
    errno = 0;
    return proc_listpids(CHILDREN_OF, (uint32_t)pid, found, sizeof found) > 0 || errno; // 0 is also the answer to an error
}

NSArray<NSDictionary *> *HOldApps(NSArray<NSNumber *> *old, NSDictionary<NSNumber *, NSString *> *procs, NSMutableSet<NSNumber *> *hidden) {
    if (!old.count) return @[];
    NSMutableDictionary *owner = [NSMutableDictionary dictionary]; // family: pid of the app
    for (NSNumber *pid in procs) {
        uint64_t family = HIsApp(procs[pid]) ? familyOf(pid.intValue) : 0;
        if (family) owner[@(family)] = pid;
    }
    NSMutableDictionary<NSNumber *, NSMutableOrderedSet *> *groups = [NSMutableDictionary dictionary]; // first pid: all that end together
    for (NSNumber *pid in old) {
        // A web process alone is never ended: that would leave an empty page behind in its app.
        NSNumber *first = HIsApp(procs[pid]) ? pid : owner[@(familyOf(pid.intValue))] ?: pid;
        if (!groups[first]) groups[first] = [NSMutableOrderedSet orderedSetWithObject:first];
        [groups[first] addObject:pid];
    }
    NSDictionary *state = states();
    NSMutableArray *out = [NSMutableArray array];
    for (NSNumber *first in [groups.allKeys sortedArrayUsingSelector:@selector(compare:)]) {
        NSString *path = procs[first];
        BOOL app = HIsApp(path), web = [path.lastPathComponent hasPrefix:@"com.apple.WebKit."], paused = !web;
        NSData *d = app ? HReadFile([path.stringByDeletingLastPathComponent stringByAppendingPathComponent:@"Info.plist"], 4 << 20, NULL) : nil;
        id info = d ? [NSPropertyListSerialization propertyListWithData:d options:0 format:NULL error:NULL] : nil;
        if (![info isKindOfClass:NSDictionary.class]) { info = @{}; paused &= !app; } // unknown what this is, so leave it alone
        // Parts of iOS in the form of an app, like the wallpaper: nobody can open or close them.
        if ([info[@"SBAppTags"] isKindOfClass:NSArray.class] && [info[@"SBAppTags"] containsObject:@"hidden"]) { [hidden addObjectsFromArray:groups[first].array]; continue; }
        for (NSNumber *pid in groups[first]) paused &= mayEnd(state[pid], app) && !hasChildren(pid.intValue);
        NSString *(^text)(NSString *) = ^NSString *(NSString *k) { return [info[k] isKindOfClass:NSString.class] && [info[k] length] ? HPlain(info[k]) : nil; };
        [out addObject:@{@"bundle": text(@"CFBundleIdentifier") ?: @"", @"name": text(@"CFBundleDisplayName") ?: text(@"CFBundleName") ?: HPlain(path.lastPathComponent ?: @"?"),
                         @"paused": paused ? @YES : @NO, @"pids": groups[first].array}];
    }
    return out;
}

NSDictionary *HRestart(void) {
    NSDictionary *procs = HProcesses();
    NSArray *apps = HVerify()[@"old_apps"];
    NSDictionary *state = states(), *now = HProcesses(); // again: an app may have been opened meanwhile
    NSMutableArray<NSString *> *ended = [NSMutableArray array], *inUse = [NSMutableArray array];
    NSMutableArray<NSNumber *> *waitFor = [NSMutableArray array];
    for (NSDictionary *a in apps) {
        NSArray<NSNumber *> *pids = a[@"pids"];
        BOOL app = HIsApp(now[pids[0]]), ok = [a[@"paused"] boolValue];
        for (NSNumber *pid in pids) ok &= mayEnd(state[pid], app) && !hasChildren(pid.intValue) && [now[pid] isEqual:procs[pid]];
        if (ok && !kill(pids[0].intValue, SIGKILL)) { // its web processes end with it; make sure of it
            for (NSUInteger i = 1; i < pids.count; i++) kill(pids[i].intValue, SIGKILL);
            [ended addObject:a[@"name"]];
            [waitFor addObjectsFromArray:pids];
        } else [inUse addObject:a[@"name"]];
    }
    for (int i = 0; i < 30; i++) { // the next check must not find them
        BOOL left = NO;
        for (NSNumber *pid in waitFor) left |= !kill(pid.intValue, 0);
        if (!left) break;
        usleep(100000);
    }
    return @{@"ended": ended, @"in_use": inUse};
}

int HCmdRestart(BOOL json) {
    if (!HNeedRoot()) return H_FAIL;
    NSDictionary *r = HRestart();
    if (json) { HPrintJSON(r); return H_OK; }
    NSArray *ended = r[@"ended"], *inUse = r[@"in_use"];
    if (ended.count) HOut(@"Were paused with old settings; they start with the current ones when you open them: %@", [ended componentsJoinedByString:@", "]);
    if (inUse.count) HOut(@"In use, so left alone. Close them and open them again: %@", [inUse componentsJoinedByString:@", "]);
    if (!ended.count && !inUse.count) HOut(@"No open app has old settings.");
    return H_OK;
}
