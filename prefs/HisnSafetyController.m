#import "HisnUI.h"

@implementation HisnSafetyController {
    NSString *_copied;
    BOOL _checking;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = HisnL(@"SAFETY");
}

static HisnRow *good(NSString *title, NSString *sub) {
    HisnRow *r = [HisnRow title:title sub:sub value:nil];
    r.symbol = @"checkmark.circle.fill"; r.color = UIColor.systemGreenColor;
    return r;
}
static HisnRow *look(NSString *title, NSString *sub) {
    HisnRow *r = [HisnRow title:title sub:sub value:nil];
    r.symbol = @"exclamationmark.triangle.fill"; r.color = UIColor.systemOrangeColor;
    return r;
}
static HisnRow *unknown(NSString *title) {
    HisnRow *r = [HisnRow title:title sub:nil value:nil];
    r.symbol = @"minus.circle";
    return r;
}

- (HisnRow *)command:(NSString *)command {
    __weak HisnSafetyController *weakSelf = self;
    HisnRow *r = [HisnRow title:HisnLatin(command) sub:nil value:HisnL([_copied isEqual:command] ? @"COPIED" : @"SC_COPY")];
    r.code = YES;
    r.tap = ^{
        HisnSafetyController *page = weakSelf;
        if (!page) return;
        UIPasteboard.generalPasteboard.string = command;
        page->_copied = command;
        [page update];
        UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, HisnL(@"COPIED"));
    };
    return r;
}

- (HisnSection *)traces:(HisnSafety *)s {
    NSMutableArray *rows = [NSMutableArray array];
    BOOL strong = NO, soft = NO;
    for (HisnFinding *f in s.findings) {
        NSString *key = [@"SC_FIND_" stringByAppendingString:f.kind], *title = HisnL(key);
        [rows addObject:look([title isEqual:key] ? HisnL(@"SC_FIND_other") : title, f.subject ? HisnLatin(f.subject) : nil)];
        if ([f.kind isEqual:@"process_path"]) soft = YES; else strong = YES;
    }
    if (!rows.count && s.hasScan) [rows addObject:good(HisnL(@"SC_TRACES_OK"), [NSString stringWithFormat:HisnL(@"SC_TRACES_OK_SUB"), HisnNumber(s.paths), HisnNumber(s.hashes)])];
    BOOL named = NO;
    for (HisnFinding *f in s.findings) named |= [f.kind isEqual:@"shutdown"];
    if (s.shutdownChecked && !named) [rows addObject:good(HisnL(@"SC_SHUTDOWN_OK"), [NSString stringWithFormat:HisnL(@"SC_SHUTDOWN_SUB"), HisnNumber(s.shutdownEntries)])];
    return rows.count ? [HisnSection header:HisnL(@"SC_TRACES") footer:strong ? HisnL(@"SC_NEXT") : soft ? HisnL(@"SC_NEXT_SOFT") : nil rows:rows] : nil;
}

- (HisnSection *)access:(HisnSafety *)s {
    NSMutableArray *rows = [NSMutableArray array];
    for (NSString *risk in s.accessRisks) {
        if ([risk hasPrefix:@"default_password_"]) {
            BOOL root = [risk hasSuffix:@"_root"];
            [rows addObject:look(HisnL(root ? @"SC_PW_root" : @"SC_PW_mobile"), HisnL(@"SC_PW_SUB"))];
            [rows addObject:[self command:root ? @"sudo passwd root" : @"sudo passwd mobile"]];
        } else {
            NSString *key = @{@"ssh_password": @"SC_SSH_PW", @"ssh_root_login": @"SC_SSH_ROOT", @"debug_server": @"SC_DEBUG"}[risk];
            [rows addObject:key ? look(HisnL(key), HisnL([key stringByAppendingString:@"_SUB"])) : look(HisnL(@"SC_FIND_other"), HisnLatin(risk))];
        }
    }
    if (!rows.count && s.hasHarden) [rows addObject:good(HisnL(@"SC_ACCESS_OK"), nil)];
    return rows.count ? [HisnSection header:HisnL(@"SC_ACCESS") footer:nil rows:rows] : nil;
}

- (HisnSection *)files:(HisnSafety *)s {
    if (!s.hasHarden) return nil;
    NSMutableArray *rows = [NSMutableArray array];
    if (s.fixableFiles) {
        [rows addObject:look([NSString stringWithFormat:HisnL(@"SC_FILES_FIX"), HisnNumber(s.fixableFiles)], HisnL(@"SC_FILES_FIX_SUB"))];
        [rows addObject:[self command:@"sudo hisnctl harden --fix"]];
    }
    if (s.manualFiles) [rows addObject:look([NSString stringWithFormat:HisnL(@"SC_FILES_SKIP"), HisnNumber(s.manualFiles)], HisnL(@"SC_FILES_SKIP_SUB"))];
    if (!rows.count) [rows addObject:good(HisnL(@"SC_FILES_OK"), nil)];
    return [HisnSection header:HisnL(@"SC_FILES") footer:nil rows:rows];
}

- (HisnSection *)profiles:(HisnSafety *)s {
    if (!s.hasProfiles) return nil;
    NSMutableArray *rows = [NSMutableArray array];
    for (HisnFinding *p in s.profiles) {
        NSString *key = [@"SC_PROFILE_" stringByAppendingString:p.kind], *kind = HisnL(key);
        if ([kind isEqual:key]) kind = HisnL(@"SC_PROFILE_profile");
        [rows addObject:[HisnRow title:p.subject ? HisnLatin(p.subject) : kind sub:p.subject ? kind : nil value:nil]];
    }
    BOOL any = rows.count > 0;
    if (!any) [rows addObject:good(HisnL(@"SC_PROFILES_OK"), nil)];
    return [HisnSection header:HisnL(@"SC_PROFILES") footer:any ? HisnL(@"SC_PROFILES_NOTE") : nil rows:rows];
}

- (HisnSection *)unchecked:(HisnSafety *)s {
    NSMutableArray *rows = [NSMutableArray array], *missing = [NSMutableArray array], *closed = [NSMutableArray array];
    BOOL other = !s.hasScan || !s.hasHarden || !s.hasProfiles;
    for (HisnFinding *n in s.notes) {
        if ([n.kind isEqual:@"not_running"] && n.subject) [missing addObject:HisnLatin(n.subject)];
        else if ([n.kind isEqual:@"not_inspected"] && n.subject) [closed addObject:HisnLatin(n.subject)];
        else if ([n.kind isEqual:@"limit"] || [n.kind isEqual:@"markers_not_searched"]) [rows addObject:unknown(HisnL([@"SC_N_" stringByAppendingString:n.kind]))];
        else if (![n.kind isEqual:@"shutdown_log_unreadable"]) other = YES; // the line about the shutdown log says it
    }
    if (missing.count) [rows insertObject:unknown([NSString stringWithFormat:HisnL(@"SC_N_not_running"), [missing componentsJoinedByString:@", "]]) atIndex:0];
    if (closed.count) [rows insertObject:unknown([NSString stringWithFormat:HisnL(@"SC_N_not_inspected"), [closed componentsJoinedByString:@", "]]) atIndex:0];
    if (s.hasScan && !s.shutdownChecked) [rows addObject:unknown(HisnL(@"SC_N_shutdown"))];
    if (other) [rows addObject:unknown(HisnL(@"SC_N_other"))];
    if (!rows.count) return nil;
    __weak HisnSafetyController *weakSelf = self;
    HisnRow *link = [HisnRow title:HisnL(@"SC_UNCHECKED") sub:nil value:HisnNumber((NSInteger)rows.count)];
    link.symbol = @"minus.circle";
    link.opens = YES;
    link.tap = ^{ [weakSelf open:[[HisnFixedController alloc] initWithTitle:HisnL(@"SC_UNCHECKED") sections:@[[HisnSection header:nil footer:nil rows:rows]]]]; };
    return [HisnSection header:nil footer:nil rows:@[link]];
}

- (NSArray<HisnSection *> *)sections {
    HisnMonitor *m = HisnMonitor.shared;
    HisnSafety *s = m.safety;
    __weak HisnSafetyController *weakSelf = self;
    BOOL checking = [m isChecking:@"safety"];
    NSString *error = [m errorFor:@"safety"];
    HisnRow *run = [HisnRow title:HisnL(checking ? @"SC_RUNNING" : s ? @"SC_RERUN" : @"SC_RUN") sub:s && !checking ? [NSString stringWithFormat:HisnL(@"LAST_CHECK"), HisnTime(s.finished)] : nil value:nil];
    run.action = YES;
    run.spinning = checking;
    if (!checking) run.tap = ^{ [m check:@"safety"]; [weakSelf update]; };
    if (_checking && !checking) UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, error ? HisnL(error) : run.sub);
    _checking = checking;
    NSMutableArray *sections = [NSMutableArray arrayWithObject:[HisnSection header:nil footer:HisnL(error ?: @"SC_INTRO") rows:@[run]]];
    if (!s) return sections;
    NSInteger days = m.daysSinceRestart;
    HisnRow *restart = [HisnRow title:[NSString stringWithFormat:HisnL(@"SC_RESTART_DAYS"), HisnNumber(days)] sub:HisnL(@"SC_RESTART_SUB") value:nil];
    restart.symbol = @"restart";
    HisnSection *suggestion = days >= 7 ? [HisnSection header:HisnL(@"SC_RESTART") footer:nil rows:@[restart]] : nil;
    NSArray *results = @[[self traces:s] ?: NSNull.null, [self access:s] ?: NSNull.null, [self files:s] ?: NSNull.null, [self profiles:s] ?: NSNull.null, suggestion ?: NSNull.null, [self unchecked:s] ?: NSNull.null];
    for (id section in results) if (section != NSNull.null) [sections addObject:section];
    return sections;
}
@end
