#import "HisnUI.h"

@implementation HisnAppsController {
    BOOL _busy;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = HisnL(@"OPEN_APPS");
}

- (void)appeared {
    HisnMonitor *m = HisnMonitor.shared;
    if (!m.verify || -m.verify.finished.timeIntervalSinceNow > 10) [m check:@"verify"];
}

- (HisnRow *)rowFor:(HisnApp *)a {
    // result: string key, symbol
    HisnState state = HisnMonitor.shared.state;
    NSString *off = state == HisnStateStoppedItself || state == HisnStateKilled ? @"S_OFF_T" : @"OA_OFF"; // not turned off here by the user
    NSArray *text = @{@"active": @[@"OA_ACTIVE", @"checkmark.circle.fill"], @"off": @[off, @"minus.circle"], @"outdated": @[@"OA_OUTDATED", @"arrow.clockwise"],
                      @"partial": @[@"OA_PARTIAL", @"exclamationmark.triangle.fill"], @"not_loaded": @[@"OA_NOT_LOADED", @"exclamationmark.triangle.fill"],
                      @"native_lockdown": @[@"OA_NATIVE", @"checkmark.circle.fill"], @"rwx": @[@"OA_RWX", @"exclamationmark.triangle.fill"],
                      @"not_started": @[@"OA_NOT_STARTED", @"circle"]}[a.result] ?: @[@"OA_UNKNOWN", @"questionmark.circle"];
    NSMutableArray *sub = [NSMutableArray array];
    if ([a.name isEqual:@"web"]) [sub addObject:HisnL(@"OA_WEB_SUB")];
    if ([a.result isEqual:@"not_started"]) [sub addObject:HisnL(@"OA_NOT_STARTED_SUB")];
    for (NSString *f in [a.failures.allObjects sortedArrayUsingSelector:@selector(compare:)]) [sub addObject:HisnL(HisnTitleKeyForFailure(f))];
    if (a.rejectedImages) [sub addObject:[NSString stringWithFormat:HisnL(@"OA_REJECTED"), HisnNumber(a.rejectedImages)]];
    HisnRow *r = [HisnRow title:HisnAppName(a.name) sub:[sub componentsJoinedByString:@"\n"] value:HisnL(text[0])];
    r.symbol = text[1];
    r.color = a.needsAttention ? UIColor.systemOrangeColor : [text[1] isEqual:@"checkmark.circle.fill"] ? UIColor.systemGreenColor : nil;
    return r;
}

static NSString *line(NSString *key, NSInteger n) { return [NSString stringWithFormat:HisnL(key), HisnNumber(n)]; }

- (HisnRow *)fixRow:(HisnFix *)f {
    HisnMonitor *m = HisnMonitor.shared;
    HisnRow *r = [HisnRow title:HisnL(HisnTitleKey(f.key)) sub:nil value:nil];
    r.symbol = @"minus.circle";
    if (!HisnFixNeeded(f.key, m.version)) { r.value = HisnL(@"FIX_BY_APPLE"); r.symbol = @"checkmark.circle"; return r; }
    if (!f.on) { r.value = HisnL(@"OA_OFF"); if (f.old) r.sub = line(@"FIX_OLD", f.old); return r; }
    NSMutableArray *lines = [NSMutableArray array];
    if (f.failed) [lines addObject:line(@"FIX_FAILED", f.failed)];
    if (f.without) [lines addObject:line(@"FIX_WITHOUT", f.without)];
    if (f.old) [lines addObject:line(@"FIX_OLD", f.old)];
    if (f.refused) [lines addObject:line(@"FIX_REFUSED", f.refused)];
    r.sub = [lines componentsJoinedByString:@"\n"];
    BOOL waits = f.old && !f.covered, partial = f.failed || f.without;
    r.value = HisnL(partial ? @"OA_PARTIAL" : waits ? @"FIX_WAITS" : f.covered ? @"OA_ACTIVE" : @"FIX_READY");
    r.symbol = partial ? @"exclamationmark.triangle.fill" : waits ? @"arrow.clockwise" : f.covered ? @"checkmark.circle.fill" : @"circle";
    r.color = partial || waits ? UIColor.systemOrangeColor : f.covered ? UIColor.systemGreenColor : nil;
    return r;
}

- (HisnSection *)fixes:(HisnVerify *)v {
    NSMutableArray *rows = [NSMutableArray array];
    BOOL old = NO;
    for (HisnFix *f in v.fixes) { [rows addObject:[self fixRow:f]]; old |= f.old > 0; }
    NSUInteger without = v.withoutFixes.count;
    if (without) {
        NSMutableArray *names = [NSMutableArray array];
        for (NSString *n in v.withoutFixes) [names addObject:HisnLatin(n)];
        HisnRow *r = [HisnRow title:line(@"FIX_WITHOUT", (NSInteger)without) sub:HisnShortList(names) value:nil];
        r.symbol = @"circle.dashed";
        [rows addObject:r];
    }
    NSString *footer = HisnL(@"FIX_FOOTER");
    if (old || v.rebootFor.count) footer = [NSString stringWithFormat:@"%@\n%@", footer, HisnL(@"FIX_REBOOT")];
    if (without) footer = [NSString stringWithFormat:@"%@\n%@", footer, HisnL(@"FIX_NEVER")];
    return [HisnSection header:HisnL(@"ADV_FIXES") footer:footer rows:rows];
}

- (NSArray<HisnSection *> *)sections {
    HisnMonitor *m = HisnMonitor.shared;
    __weak HisnAppsController *weakSelf = self;
    HisnVerify *v = m.verify;
    BOOL checking = [m isChecking:@"verify"];
    HisnRow *check = [HisnRow title:HisnL(@"CHECK_NOW") sub:v ? [NSString stringWithFormat:HisnL(@"LAST_CHECK"), HisnTime(v.finished)] : nil value:nil];
    check.action = YES;
    check.spinning = checking;
    if (!checking) check.tap = ^{ [m check:@"verify"]; [weakSelf update]; };
    NSString *error = [m errorFor:@"restart"] ?: [m errorFor:@"verify"];
    BOOL busy = checking || [m isChecking:@"restart"];
    if (_busy && !busy) UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification,
        error || !v ? HisnL(error ?: @"SC_FAILED") : [NSString stringWithFormat:HisnL(@"OPEN_APPS_VALUE"), HisnNumber((NSInteger)v.workingCount), HisnNumber((NSInteger)v.openCount)]);
    _busy = busy;
    HisnRow *restart = [self restartRow];
    NSMutableOrderedSet *names = [NSMutableOrderedSet orderedSet];
    for (HisnOldApp *a in v.oldApps) if (a.paused) [names addObject:HisnOldAppName(a)];
    if (names.count) restart.sub = HisnList(names.array);
    NSMutableArray *sections = [NSMutableArray arrayWithObject:[HisnSection header:nil footer:error ? HisnL(error) : restart ? HisnL(@"RESTART_FOOTER") : nil rows:restart ? @[restart, check] : @[check]]];
    if (!v) return sections;
    NSMutableArray *rows = [NSMutableArray array];
    for (HisnApp *a in v.apps) [rows addObject:[self rowFor:a]];
    if (!rows.count) [rows addObject:[HisnRow title:HisnL(@"OPEN_APPS_NONE") sub:nil value:nil]];
    [sections addObject:[HisnSection header:nil footer:HisnL(@"OA_FOOTER") rows:rows]];
    if (v.fixes.count) [sections addObject:[self fixes:v]];
    return sections;
}
@end
