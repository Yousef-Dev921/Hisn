#import "HUtil.h"
#import <dlfcn.h>
#import <sys/stat.h>
#import <unistd.h>

// Siri, and Today View with Search, on the locked device. These are Apple's own switches, the ones under "Allow Access When
// Locked" in Settings > Face ID & Passcode. Hisn only turns them off, and only turns on again what it turned off itself.
static NSString *const kOffByUs = @"lock_screen_off_by_hisn";
static NSArray<NSString *> *settings(void) { return @[@"allowAssistantWhileLocked", @"allowLockScreenTodayView"]; }

@interface NSObject (HManagedConfiguration)
+ (id)sharedConnection;
- (int)effectiveBoolValueForSetting:(NSString *)s;
- (void)setBoolValue:(BOOL)v forSetting:(NSString *)s;
@end

enum { LOCK_UNKNOWN = 0, LOCK_ALLOWED = 1, LOCK_OFF = 2 }; // Apple's numbers

static id connection(void) {
    static id c;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        dlopen("/System/Library/PrivateFrameworks/ManagedConfiguration.framework/ManagedConfiguration", RTLD_LAZY);
        Class k = NSClassFromString(@"MCProfileConnection");
        id shared = [k respondsToSelector:@selector(sharedConnection)] ? [k sharedConnection] : nil;
        if ([shared respondsToSelector:@selector(effectiveBoolValueForSetting:)] && [shared respondsToSelector:@selector(setBoolValue:forSetting:)]) c = shared;
    });
    return c;
}
static int lockGet(NSString *key) {
    return [connection() effectiveBoolValueForSetting:key];
}
static void lockSet(NSString *key, BOOL on) {
    [connection() setBoolValue:on forSetting:key];
}

static BOOL change(NSString *key, BOOL on) {
    lockSet(key, on);
    for (int i = 0; i < 20; i++) { // the service answers before every reader sees the new value
        if (lockGet(key) == (on ? LOCK_ALLOWED : LOCK_OFF)) return YES;
        usleep(50000);
    }
    return NO;
}

BOOL HLockScreenIsOff(void) {
    for (NSString *k in settings()) if (lockGet(k) != LOCK_OFF) return NO;
    return YES;
}

BOOL HSyncLockScreen(BOOL want) {
    NSMutableDictionary *state = [HReadPlist(H_STATE) ?: @{} mutableCopy];
    NSMutableArray *ours = [NSMutableArray array];
    if ([state[kOffByUs] isKindOfClass:NSArray.class]) for (id k in state[kOffByUs]) if ([settings() containsObject:k]) [ours addObject:k];
    BOOL ok = YES, changed = NO;
    NSString *e = nil;
    for (NSString *k in settings()) {
        BOOL mine = [ours containsObject:k];
        if (!want && !mine) continue;
        int now = lockGet(k);
        if (now == LOCK_UNKNOWN) { HErr(@"cannot read the Lock Screen setting %@", k); ok = NO; continue; }
        if (want && now == LOCK_ALLOWED) {
            if (!mine) { // recorded first, so that an interrupted run can still be undone
                [ours addObject:k];
                state[kOffByUs] = ours;
                if (!HWritePlist(H_STATE, state, &e)) { HErr(@"%@", e); return NO; }
            }
            if (change(k, NO)) changed = YES;
            else { HErr(@"could not turn off the Lock Screen setting %@", k); ok = NO; }
        } else if (!want) {
            if (now == LOCK_OFF && !change(k, YES)) { HErr(@"could not turn the Lock Screen setting %@ on again", k); ok = NO; continue; }
            changed = YES;
            [ours removeObject:k];
            state[kOffByUs] = ours;
            if (!HWritePlist(H_STATE, state, &e)) { HErr(@"%@", e); return NO; }
        }
    }
    if (changed && want) HOut(@"Siri, Today View and Search: off while the device is locked.");
    if (changed && !want) HOut(@"Siri, Today View and Search on the Lock Screen: restored to your previous setting.");
    return ok;
}
