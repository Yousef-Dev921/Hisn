#import "HisnUI.h"

// The tapped level becomes the one in use. Changes from Advanced or Quick Setup are lost then, so the page asks first.
static void choose(HisnPage *page, NSInteger level) {
    HisnStore *store = HisnMonitor.shared.store;
    NSUInteger changed = store.changedKeys.count;
    if (level == store.level && !changed) return;
    if (!changed) { [page saved:[store setLevel:level]]; return; }
    __weak HisnPage *weakPage = page;
    BOOL same = level == store.level; // then only the own changes are replaced, the same as Reset on the Advanced page
    NSString *body = same ? [NSString stringWithFormat:HisnL(@"COUNT_ITEM"), HisnL(@"ADV_CHANGED"), HisnNumber((NSInteger)changed)]
                          : [NSString stringWithFormat:HisnL(@"CLEAR_BODY"), HisnNumber((NSInteger)changed)];
    [page alert:HisnL(same ? @"RESET" : @"CLEAR_TITLE") body:body action:HisnL(same ? @"RESET" : @"CHANGE_LEVEL")
        handler:^{ [weakPage saved:[store setLevel:level]]; }];
}

// On iOS 15 level 4 has only the switches of Hisn itself, because Lockdown Mode came with iOS 16.
static BOOL without(NSInteger level) { return level == HISN_LEVELS && !HisnMonitor.shared.hasLockdownMode; }
static NSString *summary(NSInteger level) { return HisnL(without(level) ? @"LV4_SUB_OLD" : [NSString stringWithFormat:@"LV%ld_SUB", (long)level]); }

// Four choices on one screen. What a level does in detail is behind its "i" button.
@implementation HisnLevelController {
    HisnReport *_report;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = HisnL(@"LEVEL");
    __weak HisnLevelController *weakSelf = self;
    [self loadReport:^(HisnReport *r) {
        HisnLevelController *page = weakSelf;
        if (!page) return;
        page->_report = r;
        [page update];
    }];
}

- (NSArray<HisnSection *> *)sections {
    __weak HisnLevelController *weakSelf = self;
    HisnStore *store = HisnMonitor.shared.store;
    NSMutableArray *rows = [NSMutableArray array];
    BOOL custom = store.changedKeys.count > 0;
    for (NSInteger level = 1; level <= HISN_LEVELS; level++) {
        NSInteger count[HisnStatusCount] = {0};
        for (HisnEntry *e in _report.entries) count[[e statusAtLevel:level]]++;
        BOOL mine = store.level == level;
        HisnRow *r = [HisnRow title:mine && custom ? [NSString stringWithFormat:HisnL(@"LEVEL_CUSTOM"), HisnLevelName(level)] : HisnLevelName(level) sub:summary(level) value:nil];
        if (_report && !_report.tooOld) r.sub = [NSString stringWithFormat:@"%@\n%@", r.sub, HisnCounts(count)];
        r.bold = r.radio = YES;
        r.checked = mine;
        r.tap = ^{ if (weakSelf) choose(weakSelf, level); };
        r.info = ^{ [weakSelf open:[[HisnLevelDetailController alloc] initWithLevel:level]]; };
        [rows addObject:r];
    }
    HisnRow *setup = [HisnRow title:HisnL(@"SU_TITLE") sub:HisnL(@"SU_ROW_SUB") value:nil];
    setup.symbol = @"setup"; setup.color = UIColor.systemPurpleColor; setup.tile = setup.opens = YES;
    setup.tap = ^{ if (weakSelf) HisnPresentSetup(weakSelf, ^(BOOL ok) { [weakSelf saved:ok]; }); };
    return @[[HisnSection header:nil footer:HisnMonitor.shared.running ? nil : HisnL(@"RP_OFF") rows:rows], [HisnSection header:nil footer:nil rows:@[setup]]];
}
@end

@implementation HisnLevelDetailController {
    NSInteger _level;
    HisnReport *_report;
    BOOL _loaded;
}

- (instancetype)initWithLevel:(NSInteger)level {
    if ((self = [super init])) _level = level;
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = HisnLevelName(_level);
    __weak HisnLevelDetailController *weakSelf = self;
    [self loadReport:^(HisnReport *r) {
        HisnLevelDetailController *page = weakSelf;
        if (!page) return;
        page->_report = r;
        page->_loaded = YES;
        [page update];
    }];
}

// The strings FORMAT with 1, 2, 3... as long as they exist.
static NSString *lines(NSString *first, NSString *format) {
    NSMutableArray *out = [NSMutableArray array];
    if (first) [out addObject:first];
    for (int i = 1; ; i++) {
        NSString *key = [format stringByAppendingFormat:@"%d", i], *text = HisnL(key);
        if ([text isEqual:key]) break;
        NSString *shown = HisnLevelLine(key, HisnMonitor.shared.version);
        if (shown) [out addObject:HisnL(shown)];
    }
    return [out componentsJoinedByString:@"\n"];
}

- (HisnRow *)count:(HisnStatus)status {
    NSInteger all = 0, exploited = 0;
    for (HisnEntry *e in _report.entries) if ([e statusAtLevel:_level] == status) { all++; exploited += e.exploited; }
    HisnRow *r = [HisnRow title:HisnStatusName(status) sub:_loaded ? [NSString stringWithFormat:HisnL(@"LV_EXPLOITED"), HisnNumber(exploited)] : nil value:_loaded ? HisnNumber(all) : @"…"];
    r.symbol = HisnStatusSymbol(status);
    r.color = HisnStatusColor(status);
    return r;
}

- (NSArray<HisnSection *> *)sections {
    __weak HisnLevelDetailController *weakSelf = self;
    HisnMonitor *m = HisnMonitor.shared;
    NSInteger level = _level;
    HisnRow *head = [HisnRow title:HisnLevelName(level) sub:summary(level) value:nil], *use = [HisnRow title:HisnL(@"LV_USE") sub:nil value:nil];
    head.big = YES; head.color = UIColor.systemBlueColor;
    head.symbol = [NSString stringWithFormat:@"level%ld", (long)level];
    if (m.store.level == level && !m.store.changedKeys.count) { use.title = HisnL(m.running ? @"LV_IN_USE" : @"RP_OFF"); use.checked = m.running; }
    else { use.action = YES; use.tap = ^{ if (weakSelf) choose(weakSelf, level); }; }
    NSMutableArray *sections = [NSMutableArray arrayWithObject:[HisnSection header:nil footer:nil rows:@[head, use]]];

    BOOL fixes = NO;
    for (NSString *k in HisnFixKeys()) fixes |= HisnFixNeeded(k, m.version) && [HLevelDefaults(1)[k] isEqual:@"1"]; // not on a version that has all of them from Apple
    NSString *below = level > 1 ? HisnLevelName(level - 1) : nil, *number = [NSString stringWithFormat:@"LV%ld_", (long)level];
    HisnRow *gains = [HisnRow title:without(level) ? [@[[NSString stringWithFormat:HisnL(@"LV_GAIN_BELOW"), below], HisnL(HisnLevelLine(@"LV4_GAIN_OLD", m.version)), HisnL(@"LV4_GAIN_2")] componentsJoinedByString:@"\n"] : lines(below ? [NSString stringWithFormat:HisnL(@"LV_GAIN_BELOW"), below] : fixes ? HisnL(@"LV_GAIN_FIXES") : nil, [number stringByAppendingString:@"GAIN_"]) sub:nil value:nil];
    gains.bullet = @"plus.circle.fill"; gains.color = UIColor.systemGreenColor;
    NSString *first = below ? [NSString stringWithFormat:HisnL(@"LV_COST_BELOW"), below] : nil, *lost = lines(first, [number stringByAppendingString:@"COST_"]);
    if (without(level)) {
        NSMutableArray *old = [NSMutableArray arrayWithObjects:first, HisnL(@"LV4_COST_1"), HisnL(@"LV4_COST_6"), nil];
        if (HisnLevelLine(@"LV4_COST_OLD", m.version)) [old insertObject:HisnL(@"LV4_COST_OLD") atIndex:2];
        lost = [old componentsJoinedByString:@"\n"];
    }
    HisnRow *costs = [HisnRow title:lost sub:nil value:nil];
    costs.bullet = @"minus.circle.fill"; costs.color = UIColor.systemOrangeColor;
    [sections addObject:[HisnSection header:HisnL(@"GAINS") footer:nil rows:@[gains]]];
    [sections addObject:[HisnSection header:HisnL(@"COSTS") footer:HisnL(@"LV_MEASURED") rows:@[costs]]];

    if (_loaded && (!_report || _report.tooOld)) {
        NSString *text = _report ? [NSString stringWithFormat:HisnL(@"RP_DB_OLD"), HisnIOS(m.version)] : HisnL(@"RP_DB_MISSING");
        [sections addObject:[HisnSection header:HisnL(@"REPORT") footer:nil rows:@[[HisnRow title:text sub:nil value:nil]]]];
        return sections;
    }
    NSInteger added = 0;
    for (HisnEntry *e in _report.entries) added += [e isAddedByLevel:level];
    HisnRow *list = [HisnRow title:HisnL(@"LV_ADDS") sub:nil value:_loaded ? HisnNumber(added) : @"…"];
    list.opens = YES;
    list.tap = ^{ [weakSelf open:[[HisnReportController alloc] initWithAddedLevel:level]]; };
    NSString *source = [NSString stringWithFormat:HisnL(@"LV_SOURCE"), HisnIOS(m.version), _loaded ? HisnDay(_report.generated) : @"…"];
    NSMutableArray *words = [NSMutableArray array];
    for (HisnStatus s = HisnStatusBlocked; s <= HisnStatusGeneral; s++) [words addObject:[NSString stringWithFormat:HisnL(@"COUNT_ITEM"), HisnStatusName(s), HisnStatusText(s)]];
    [words addObject:source];
    [sections addObject:[HisnSection header:HisnL(@"REPORT") footer:[words componentsJoinedByString:@"\n\n"] rows:@[[self count:HisnStatusBlocked], [self count:HisnStatusRepaired], [self count:HisnStatusReduced], [self count:HisnStatusGeneral], list]]];
    return sections;
}
@end
