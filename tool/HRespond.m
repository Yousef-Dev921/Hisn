#import "HUtil.h"
#import <fcntl.h>
#import <sys/file.h>
#import <sys/stat.h>
#import <unistd.h>

// `hisnctl respond`, started by launchd when the Settings page writes a request. Settings runs as mobile and cannot look
// into other processes, so it asks here. A request holds an id and one of four fixed words, nothing else is read from it.
enum { MAX_AGE = 300, REPEAT_SAFETY = 30 }; // seconds

static NSDictionary *readRequest(struct timespec *written) {
    struct stat st; BOOL broken;
    if (lstat(H_REQUEST.fileSystemRepresentation, &st)) return nil;
    NSDictionary *r = HReadMobilePlist(H_REQUEST, 4096, &broken);
    if (broken) return nil;
    id ident = r[@"id"], run = r[@"run"];
    if (![ident isKindOfClass:NSString.class] || [ident length] != 36 || ![[NSUUID alloc] initWithUUIDString:ident] ||
        ![run isKindOfClass:NSString.class] || ![@[@"verify", @"safety", @"restart", @"enable"] containsObject:run]) {
        HErr(@"the request is not valid; ignored");
        return nil;
    }
    time_t age = time(NULL) - st.st_mtimespec.tv_sec;
    if (age > MAX_AGE || age < -60) return nil; // left over, for example from before a restart
    *written = st.st_mtimespec;
    return @{@"id": ident, @"run": run};
}

static BOOL save(NSDictionary *result) {
    NSData *d = [NSJSONSerialization isValidJSONObject:result] ? [NSJSONSerialization dataWithJSONObject:result options:NSJSONWritingSortedKeys error:NULL] : nil;
    return d && HSaveResult(result[@"run"], d);
}

static BOOL answer(NSString *ident, NSString *run) {
    NSData *old = HReadMobile([NSString stringWithFormat:H_RESULT, run], 8 << 20, NULL);
    id last = old ? [NSJSONSerialization JSONObjectWithData:old options:NSJSONReadingMutableContainers error:NULL] : nil;
    if (![last isKindOfClass:NSMutableDictionary.class]) last = nil;
    if ([last[@"id"] isEqual:ident] && ![last[@"state"] isEqual:@"running"]) return YES; // launchd can start this twice for one request
    time_t now = time(NULL);
    long long since = [last[@"finished"] isKindOfClass:NSNumber.class] ? now - [last[@"finished"] longLongValue] : -1;
    if ([run isEqual:@"safety"] && [last[@"run"] isEqual:run] && [last[@"state"] isEqual:@"done"] && since >= 0 && since < REPEAT_SAFETY) {
        last[@"id"] = ident;
        return save(last);
    }
    NSMutableDictionary *r = [@{@"schema": @1, @"id": ident, @"run": run, @"state": @"running", @"error": @"", @"started": @(now), @"finished": @0, @"boot": @(HBootTime())} mutableCopy];
    if (!save(r)) return NO;
    NSString *error = @"";
    @try {
        if (![run isEqual:@"safety"]) {
            if ([run isEqual:@"restart"]) r[@"restart"] = HRestart();
            struct stat st;
            r[@"policy_mtime"] = @(stat(H_POLICY.fileSystemRepresentation, &st) ? 0 : st.st_mtimespec.tv_sec);
            r[@"verify"] = HVerify();
        } else {
            NSString *e = nil;
            NSDictionary *scan = HScan(&e);
            if (scan) { r[@"scan"] = scan; r[@"harden"] = HHardenCheck(); }
            else { error = @"trace_list_unreadable"; HErr(@"cannot load the trace list: %@", e); }
        }
        if (![NSJSONSerialization isValidJSONObject:r]) error = @"internal";
    } @catch (NSException *x) { error = @"internal"; HErr(@"%@: %@", run, x.reason); }
    if (error.length) [r removeObjectsForKeys:@[@"verify", @"restart", @"scan", @"harden"]];
    r[@"state"] = error.length ? @"failed" : @"done";
    r[@"error"] = error;
    r[@"finished"] = @(time(NULL));
    return save(r) && !error.length;
}

// Turns Hisn on again only if it was already off when the person asked.
static BOOL enable(struct timespec asked) {
    struct stat st;
    if (lstat(H_KILL.fileSystemRepresentation, &st)) return YES;
    struct timespec off = st.st_mtimespec;
    if (off.tv_sec > asked.tv_sec || (off.tv_sec == asked.tv_sec && off.tv_nsec > asked.tv_nsec)) return YES;
    return HCmdSwitch(NO) == H_OK;
}

int HCmdRespond(void) {
    if (!HNeedRoot()) return H_FAIL;
    // Not the lock of `apply`: a long search must not delay a change of the settings.
    // Its own root-only file: any app could hold a lock on the folder itself.
    int lock = open([H_ETC stringByAppendingString:@"/.lock-respond"].fileSystemRepresentation, O_RDWR | O_CREAT | O_NOFOLLOW | O_CLOEXEC, 0600);
    if (lock < 0) { HErr(@"cannot lock %@: %s", H_ETC, strerror(errno)); return H_FAIL; }
    if (flock(lock, LOCK_EX | LOCK_NB)) { close(lock); return H_OK; } // the running one looks for new requests itself
    BOOL ok = YES;
    NSString *done = nil;
    for (int i = 0; i < 5; i++) @autoreleasepool { // again: a request that came during a long search would be lost
        struct timespec asked = {0};
        NSDictionary *r = readRequest(&asked);
        if (!r || [r[@"id"] isEqual:done]) break;
        done = r[@"id"];
        ok &= [r[@"run"] isEqual:@"enable"] ? enable(asked) : answer(done, r[@"run"]);
        // After the answer, so nobody waits for it: a program that keeps asking gets one check per second.
        if (![r[@"run"] isEqual:@"safety"]) sleep(1);
    }
    close(lock);
    return ok ? H_OK : H_FAIL;
}
