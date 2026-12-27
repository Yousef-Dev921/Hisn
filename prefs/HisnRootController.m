#import "HisnUI.h"

NSString *HisnStateTitleKey(HisnState state) {
    switch (state) {
        case HisnStateMissing: return @"S_MISSING_T";
        case HisnStateSafeMode: return @"S_SAFE_T";
        case HisnStateStoppedItself: return @"S_AUTO_T";
        case HisnStateKilled: return @"S_KILL_T";
        case HisnStateApplying: return @"S_APPLYING_T";
        case HisnStateNotApplied: return @"S_NOTAPPLIED_T";
        case HisnStateOff: return @"S_OFF_T";
        case HisnStateChecking:
        case HisnStateCheckFailed:
        case HisnStateNothingOpen: return @"S_IDLE_T";
        case HisnStateWorking: return @"S_ON_T";
        case HisnStateReboot: return @"S_REBOOT_T";
        case HisnStateReopen: return @"S_REOPEN_T";
        case HisnStateNotLoaded:
        case HisnStateUnsupported: break;
    }
    return @"S_PART_T";
}

@implementation HisnRootController {
    BOOL _checking, _asked;
    HisnReport *_report;
    NSDictionary *_reported; // the settings that _report is for
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = HisnL(@"TITLE");
}

// On the first visit the questions come by themselves, unless something is wrong that has to be read first.
- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    HisnMonitor *m = HisnMonitor.shared;
    if (_asked || m.store.knowsSetup || m.state <= HisnStateOff || self.presentedViewController) return;
    _asked = YES;
    [self setup];
}

- (void)setup {
    __weak HisnRootController *weakSelf = self;
    HisnPresentSetup(self, ^(BOOL ok) { [weakSelf saved:ok]; });
}

- (void)appeared {
    HisnMonitor *m = HisnMonitor.shared;
    [m refresh];
    // A result that is a few seconds old is still good when a user only comes back from another page.
    if (m.state >= HisnStateChecking && -m.verify.finished.timeIntervalSinceNow > 10) [m check:@"verify"];
}

- (NSArray<NSString *> *)appsWithResults:(NSArray<NSString *> *)results {
    NSMutableArray *names = [NSMutableArray array];
    for (HisnApp *a in HisnMonitor.shared.verify.apps) if ([results containsObject:a.result]) [names addObject:[a.name isEqual:@"web"] ? HisnL(@"WEB_APPS") : HisnAppName(a.name)];
    return names;
}

// Two lines: apps that the button ends, and apps in use that only the user can close.
- (NSString *)oldApps:(HisnVerify *)v {
    NSMutableOrderedSet *paused = [NSMutableOrderedSet orderedSet], *inUse = [NSMutableOrderedSet orderedSet];
    for (HisnOldApp *a in v.oldApps) [a.paused ? paused : inUse addObject:!a.paused && [a.title hasPrefix:@"com.apple.WebKit."] ? HisnL(@"WEB_APPS") : HisnOldAppName(a)];
    if (!paused.count && !inUse.count) [inUse addObjectsFromArray:[self appsWithResults:@[@"outdated"]]];
    NSMutableArray *lines = [NSMutableArray array];
    if (paused.count) [lines addObject:[NSString stringWithFormat:HisnL(@"S_OLD_B"), HisnShortList(paused.array)]];
    if (inUse.count) [lines addObject:[NSString stringWithFormat:HisnL(@"S_REOPEN_B"), HisnList(inUse.array)]];
    return [lines componentsJoinedByString:@"\n"];
}

- (HisnRow *)header {
    HisnMonitor *m = HisnMonitor.shared;
    NSString *ios = HisnIOS(m.version), *title = HisnStateTitleKey(m.state), *body, *symbol;
    UIColor *color;
    switch (m.state) {
        case HisnStateMissing: {
            NSMutableArray *names = [NSMutableArray array];
            for (NSString *f in m.missing) [names addObject:HisnLatin(f)];
            body = [NSString stringWithFormat:HisnL(@"S_MISSING_B"), HisnList(names)];
            symbol = @"fort.broken"; color = UIColor.systemRedColor;
            break;
        }
        case HisnStateSafeMode: body = HisnL(@"S_SAFE_B"); symbol = @"fort.off"; color = UIColor.systemGrayColor; break;
        case HisnStateStoppedItself: body = HisnL(@"S_AUTO_B"); symbol = @"fort.stop"; color = UIColor.systemRedColor; break;
        case HisnStateKilled: body = HisnL(@"S_KILL_B"); symbol = @"fort.stop"; color = UIColor.systemRedColor; break;
        case HisnStateApplying: body = HisnL(@"S_APPLYING_B"); symbol = @"fort.wait"; color = UIColor.systemGrayColor; break;
        case HisnStateNotApplied: body = HisnL(@"S_NOTAPPLIED_B"); symbol = @"fort.warn"; color = UIColor.systemOrangeColor; break;
        case HisnStateOff: body = HisnL(@"S_OFF_B"); symbol = @"fort.off"; color = UIColor.systemGrayColor; break;
        case HisnStateChecking: body = HisnL(@"S_CHECKING_B"); symbol = @"fort"; color = UIColor.systemBlueColor; break;
        case HisnStateCheckFailed: body = HisnL(@"S_CHECKFAIL_B"); symbol = @"fort"; color = UIColor.systemBlueColor; break;
        case HisnStateNothingOpen: body = HisnL(@"S_IDLE_B"); symbol = @"fort"; color = UIColor.systemBlueColor; break;
        case HisnStateWorking: body = HisnL(@"S_ON_B"); symbol = @"fort.check"; color = UIColor.systemGreenColor; break;
        case HisnStateReboot: body = HisnL(@"S_REBOOT_B"); symbol = @"fort.wait"; color = UIColor.systemOrangeColor; break;
        case HisnStateReopen: body = [self oldApps:m.verify]; symbol = @"fort.warn"; color = UIColor.systemOrangeColor; break;
        case HisnStateNotLoaded:
        case HisnStateUnsupported: {
            symbol = @"fort.warn"; color = UIColor.systemOrangeColor;
            if (m.state == HisnStateNotLoaded) body = [NSString stringWithFormat:HisnL(@"S_NOTLOADED_B"), HisnList([self appsWithResults:@[@"not_loaded"]])];
            else {
                NSMutableOrderedSet *parts = [NSMutableOrderedSet orderedSet];
                for (HisnApp *a in m.verify.apps) for (NSString *f in [a.failures.allObjects sortedArrayUsingSelector:@selector(compare:)]) [parts addObject:HisnL(HisnTitleKeyForFailure(f))];
                for (NSString *f in m.verify.failedFixes) [parts addObject:HisnL(HisnTitleKeyForFailure(f))];
                body = [NSString stringWithFormat:HisnL(@"S_UNSUPPORTED_B"), ios, HisnList(parts.count ? parts.array : [self appsWithResults:@[@"partial", @"rwx"]])];
            }
            break;
        }
    }
    HisnRow *r = [HisnRow title:HisnL(title) sub:body value:nil];
    r.big = YES; r.symbol = symbol; r.color = color;
    return r;
}

// The CVEs exploited in the wild, as one line. Read again only when the settings have changed.
- (HisnRow *)reportLink {
    HisnMonitor *m = HisnMonitor.shared;
    NSDictionary *now = @{@"policy": m.policy ?: @{}, @"running": @(m.running), @"installed": @(m.installed)};
    if (![_reported isEqual:now]) {
        _reported = now;
        __weak HisnRootController *weakSelf = self;
        [self loadReport:^(HisnReport *r) {
            HisnRootController *page = weakSelf;
            if (!page || ![page->_reported isEqual:now]) return;
            page->_report = r;
            [page update];
        }];
    }
    HisnRow *row = [self link:@"REPORT" value:nil page:HisnReportController.class symbol:@"bug" color:UIColor.systemOrangeColor];
    if (!_report || _report.tooOld) return row;
    NSInteger count[HisnStatusCount] = {0}, total = 0;
    for (HisnEntry *e in _report.entries) if (e.exploited) { count[e.status]++; total++; }
    if (!total) return row;
    row.sub = [NSString stringWithFormat:@"%@\n%@", [NSString stringWithFormat:HisnL(@"LV_EXPLOITED"), HisnNumber(total)], HisnCounts(count)];
    count[HisnStatusNone] += count[HisnStatusGeneral] + count[HisnStatusDetect]; count[HisnStatusGeneral] = count[HisnStatusDetect] = 0; // the text names only what helps
    row.bar = HisnBarOf(count);
    return row;
}

- (HisnRow *)link:(NSString *)key value:(NSString *)value page:(Class)page symbol:(NSString *)symbol color:(UIColor *)color {
    HisnRow *r = [HisnRow title:HisnL(key) sub:nil value:value];
    r.symbol = symbol; r.color = color; r.tile = YES;
    __weak HisnRootController *weakSelf = self;
    r.opens = YES;
    r.tap = ^{ [weakSelf open:[page new]]; };
    return r;
}

- (NSArray<HisnSection *> *)sections {
    HisnMonitor *m = HisnMonitor.shared;
    __weak HisnRootController *weakSelf = self;
    HisnRow *header = [self header];
    NSMutableArray *top = [NSMutableArray arrayWithObject:header];
    NSString *footer = nil;

    // Right under the status, also while protection is off: whether this iOS version is confirmed.
    HSupport *support = m.support;
    if (!support.confirmed) {
        BOOL open = support.state == HSupportUnconfirmed || support.state == HSupportOlder;
        HisnRow *r = [HisnRow title:HisnSupportTitle(support) sub:open ? HisnL(@"SP_TRY") : HisnSupportBody(support) value:nil];
        r.symbol = @"phone.check"; r.color = UIColor.systemOrangeColor; r.tile = r.opens = YES;
        r.tap = ^{ [weakSelf open:[HisnSupportController new]]; };
        [top addObject:r];
    }

    // While nothing can run, a switch that says "on" would be wrong.
    if (m.state > HisnStateKilled) {
        HisnRow *sw = [HisnRow title:HisnL(@"ENABLED") sub:nil value:nil];
        sw.on = [m.store.policy[@"enabled"] isEqual:@"1"];
        sw.toggle = ^(BOOL on) { [weakSelf saved:[m.store setEnabled:on]]; };
        HisnRow *restart = m.state == HisnStateReboot ? nil : [self restartRow]; // the reboot closes them too
        if (restart) [top addObject:restart];
        [top addObject:sw];
        NSString *error = [m errorFor:@"restart"] ?: (m.state == HisnStateCheckFailed ? [m errorFor:@"verify"] : nil);
        if (error || restart) footer = HisnL(error ?: @"RESTART_FOOTER");
    } else if (m.state >= HisnStateStoppedItself) {
        HisnRow *resume = [HisnRow title:HisnL(@"S_RESUME") sub:nil value:nil];
        resume.action = YES;
        resume.spinning = [m isChecking:@"enable"];
        if (!resume.spinning) resume.tap = ^{ [m check:@"enable"]; [weakSelf update]; };
        [top addObject:resume];
        NSString *error = [m errorFor:@"enable"];
        if (error) footer = HisnL(error);
    }
    BOOL checking = [m isChecking:@"verify"];
    if (m.state == HisnStateNotApplied || m.state >= HisnStateChecking) {
        HisnRow *check = [HisnRow title:HisnL(@"CHECK_NOW") sub:m.verify && !checking ? [NSString stringWithFormat:HisnL(@"LAST_CHECK"), HisnTime(m.verify.finished)] : nil value:nil];
        check.action = YES;
        check.spinning = checking;
        if (!checking) check.tap = ^{
            if (m.state == HisnStateNotApplied) [weakSelf saved:[m.store rewrite]]; // asks launchd to apply the settings again
            else { [m check:@"verify"]; [weakSelf update]; }
        };
        [top addObject:check];
    }
    BOOL busy = checking || [m isChecking:@"restart"];
    if (_checking && !busy) UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, [NSString stringWithFormat:@"%@. %@", header.title, header.sub]);
    _checking = busy;

    NSString *level = HisnLevelName(m.store.level);
    if (m.store.changedKeys.count) level = [NSString stringWithFormat:HisnL(@"LEVEL_CUSTOM"), level];
    HisnVerify *v = m.verify;
    NSString *apps = !v ? nil : !v.openCount ? HisnL(@"OPEN_APPS_NONE") : [NSString stringWithFormat:HisnL(@"OPEN_APPS_VALUE"), HisnNumber((NSInteger)v.workingCount), HisnNumber((NSInteger)v.openCount)];
    NSUInteger review = m.safety.reviewCount;
    NSString *safety = !m.safety ? HisnL(@"SAFETY_NEVER") : review ? [NSString stringWithFormat:HisnL(@"SAFETY_COUNT"), HisnNumber((NSInteger)review)]
                     : m.safety.hasScan && m.safety.hasHarden ? HisnL(@"SAFETY_CLEAR") : nil;
    HisnRow *setup = [self link:@"SU_TITLE" value:nil page:Nil symbol:@"setup" color:UIColor.systemPurpleColor];
    if (!m.store.knowsSetup) setup.sub = HisnL(@"SU_ROW_SUB");
    setup.tap = ^{ [weakSelf setup]; };
    return @[[HisnSection header:nil footer:footer rows:top],
             [HisnSection header:nil footer:nil rows:@[setup, [self link:@"LEVEL" value:level page:HisnLevelController.class symbol:[NSString stringWithFormat:@"level%ld", (long)m.store.level] color:UIColor.systemBlueColor],
                                                       [self link:@"ADVANCED" value:nil page:HisnAdvancedController.class symbol:@"switches" color:UIColor.systemGrayColor]]],
             [HisnSection header:nil footer:nil rows:@[[self reportLink],
                                                       [self link:@"OPEN_APPS" value:apps page:HisnAppsController.class symbol:@"apps" color:UIColor.systemGreenColor],
                                                       [self link:@"SAFETY" value:safety page:HisnSafetyController.class symbol:@"search" color:UIColor.systemIndigoColor]]],
             [HisnSection header:nil footer:nil rows:@[[self link:@"CR_TITLE" value:nil page:HisnCompatController.class symbol:@"summary" color:UIColor.systemTealColor],
                                                       [self link:@"ABOUT" value:nil page:HisnAboutController.class symbol:@"fort" color:UIColor.systemGrayColor]]]];
}
@end
