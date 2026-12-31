#import "HisnUI.h"

@interface HisnReportController () <UISearchResultsUpdating>
@end

@implementation HisnReportController {
    NSInteger _level;       // 0: this device now
    HisnReport *_report;
    BOOL _loaded, _all;
    NSInteger _status;      // -1: every status
    NSString *_area, *_query;
    NSArray<HisnEntry *> *_given;
}

- (instancetype)initWithEntries:(NSArray<HisnEntry *> *)entries title:(NSString *)title {
    if ((self = [self initWithAddedLevel:0])) { _given = [entries copy]; _all = _loaded = YES; self.title = title; }
    return self;
}

- (instancetype)initWithAddedLevel:(NSInteger)level {
    if ((self = [super init])) { _level = level; _status = -1; _all = level > 0; }
    return self;
}
- (instancetype)init { return [self initWithAddedLevel:0]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    if (!self.title) self.title = HisnL(@"REPORT");
    UISearchController *search = [[UISearchController alloc] initWithSearchResultsController:nil];
    search.searchResultsUpdater = self;
    search.obscuresBackgroundDuringPresentation = NO;
    search.searchBar.placeholder = HisnL(@"RP_SEARCH");
    self.navigationItem.searchController = search;
    self.navigationItem.hidesSearchBarWhenScrolling = NO;
    self.definesPresentationContext = YES;
    if (_given) { [self buildMenu]; return; }
    __weak HisnReportController *weakSelf = self;
    [self loadReport:^(HisnReport *r) {
        HisnReportController *page = weakSelf;
        if (!page) return;
        page->_report = r;
        page->_loaded = YES;
        [page buildMenu];
        [page update];
    }];
}

- (void)updateSearchResultsForSearchController:(UISearchController *)search {
    NSString *q = [search.searchBar.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    if ([q isEqual:_query ?: @""]) return;
    BOOL searched = _query.length > 0;
    _query = q;
    if (searched != (q.length > 0) && (_given || _report)) [self buildMenu]; // a search covers more areas
    [self update];
}

- (void)buildMenu {
    NSMutableSet *areas = [NSMutableSet set];
    // Only the areas that the list can show; a search looks through all CVEs.
    for (HisnEntry *e in _given ?: _report.entries)
        if (e.area.length && (_all || e.exploited || _query.length) && (!_level || [e isAddedByLevel:_level])) [areas addObject:e.area];
    if (_area) [areas addObject:_area]; // the chosen one stays, so that it can be seen
    __weak HisnReportController *weakSelf = self;
    UIAction *(^item)(NSString *, NSString *) = ^(NSString *title, NSString *area) {
        UIAction *a = [UIAction actionWithTitle:title image:nil identifier:nil handler:^(UIAction *__unused x) {
            HisnReportController *page = weakSelf;
            if (!page) return;
            page->_area = area;
            [page buildMenu];
            [page update];
        }];
        a.state = area == self->_area || [area isEqual:self->_area] ? UIMenuElementStateOn : UIMenuElementStateOff;
        return a;
    };
    NSMutableArray *items = [NSMutableArray array];
    for (NSString *a in areas) [items addObject:item(HisnWord(@"area", a), a)];
    [items sortUsingComparator:^(UIAction *a, UIAction *b) { return [a.title localizedStandardCompare:b.title]; }];
    [items insertObject:item(HisnL(@"RP_AREA_ALL"), nil) atIndex:0];
    UIImage *image = [UIImage systemImageNamed:_area ? @"line.3.horizontal.decrease.circle.fill" : @"line.3.horizontal.decrease.circle"];
    UIBarButtonItem *button = [[UIBarButtonItem alloc] initWithImage:image menu:[UIMenu menuWithTitle:HisnL(@"RP_AREA") children:items]];
    button.accessibilityLabel = HisnL(@"RP_AREA");
    button.accessibilityValue = _area ? HisnWord(@"area", _area) : nil;
    self.navigationItem.rightBarButtonItem = areas.count ? button : nil;
}

- (HisnStatus)statusOf:(HisnEntry *)e { return _level ? [e statusAtLevel:_level] : e.status; }

- (BOOL)matches:(HisnEntry *)e {
    if (_area && ![e.area isEqual:_area]) return NO;
    if (!_query.length) return YES;
    // Both the shown words and the English ones of the database.
    for (NSString *t in @[e.cveID, e.component, e.impact, e.area, HisnPartName(e), HisnWord(@"bug", e.bug), HisnWord(@"imp", e.impact), HisnWord(@"via", e.via), HisnWord(@"area", e.area)])
        if ([t rangeOfString:_query options:NSCaseInsensitiveSearch | NSDiacriticInsensitiveSearch].location != NSNotFound) return YES;
    return NO;
}

- (HisnRow *)scope:(NSString *)title all:(BOOL)all count:(NSInteger)count {
    __weak HisnReportController *weakSelf = self;
    HisnRow *r = [HisnRow title:title sub:nil value:HisnNumber(count)];
    r.checked = _all == all;
    r.tap = ^{
        HisnReportController *page = weakSelf;
        if (!page) return;
        page->_all = all;
        page->_status = -1;
        [page buildMenu];
        [page update];
    };
    return r;
}

- (NSArray<HisnSection *> *)sections {
    HisnMonitor *m = HisnMonitor.shared;
    NSString *ios = HisnIOS(m.version);
    BOOL part = _level || _given;
    if (!_given && (!_report || _report.tooOld)) {
        NSString *text = !_loaded ? HisnL(@"RP_LOADING") : _report ? [NSString stringWithFormat:HisnL(@"RP_DB_OLD"), ios] : HisnL(@"RP_DB_MISSING");
        HisnRow *r = [HisnRow title:text sub:nil value:nil];
        r.spinning = !_loaded;
        return @[[HisnSection header:nil footer:nil rows:@[r]]];
    }
    __weak HisnReportController *weakSelf = self;
    NSInteger count[HisnStatusCount] = {0}, total = 0, exploited = 0;
    NSMutableArray<HisnRow *> *list = [NSMutableArray array];
    for (HisnEntry *e in _given ?: _report.entries) {
        if (_level && ![e isAddedByLevel:_level]) continue;
        total++;
        exploited += e.exploited;
        BOOL inScope = _all || e.exploited;
        if (!inScope && !_query.length) continue; // a search covers all CVEs
        HisnStatus status = [self statusOf:e];
        if (inScope) count[status]++;
        if ((_status >= 0 && status != _status) || ![self matches:e]) continue;
        NSMutableArray *sub = [NSMutableArray array];
        if (e.component.length) [sub addObject:HisnPartName(e)];
        if (e.impact.length) [sub addObject:HisnWord(@"imp", e.impact)];
        HisnRow *r = [HisnRow title:HisnLatin(e.cveID) sub:[sub componentsJoinedByString:@" · "] value:nil]; // the rows above explain the symbols
        r.spoken = HisnStatusName(status);
        if (_all && e.exploited) r.sub = [NSString stringWithFormat:@"%@\n%@", r.sub, HisnL(@"RP_EXPLOITED")];
        r.symbol = HisnStatusSymbol(status);
        r.color = HisnStatusColor(status);
        r.opens = YES;
        r.tap = ^{ HisnEntryController *page = [[HisnEntryController alloc] initWithEntry:e]; page.planned = weakSelf.planned; [weakSelf open:page]; };
        [list addObject:r];
    }

    NSMutableArray *notes = [NSMutableArray array], *scopes = [NSMutableArray array];
    if (_level) {
        [scopes addObject:[HisnRow title:[NSString stringWithFormat:HisnL(@"RP_ADDED"), HisnLevelName(_level)] sub:nil value:HisnNumber(total)]];
        [notes addObject:[NSString stringWithFormat:HisnL(@"RP_ADDED_NOTE"), HisnLevelName(_level), ios]];
    } else if (!_given) {
        [scopes addObjectsFromArray:@[[self scope:HisnL(@"RP_EXPLOITED") all:NO count:exploited], [self scope:HisnL(@"RP_ALL") all:YES count:total]]];
        if (m.missing.count) {
            NSMutableArray *names = [NSMutableArray array];
            for (NSString *f in m.missing) [names addObject:HisnLatin(f)];
            [notes addObject:[NSString stringWithFormat:HisnL(@"S_MISSING_B"), HisnList(names)]];
        }
        if (!m.running) [notes addObject:HisnL(@"RP_OFF")];
        [notes addObject:[NSString stringWithFormat:HisnL(@"RP_NOTE"), ios]];
    }
    NSISO8601DateFormatter *iso = [NSISO8601DateFormatter new];
    iso.formatOptions = NSISO8601DateFormatWithFullDate;
    NSDate *made = _report.generated ? [iso dateFromString:_report.generated] : nil;
    if (made && -made.timeIntervalSinceNow > 90 * 86400) [notes addObject:[NSString stringWithFormat:HisnL(@"RP_DB_AGE"), HisnDay(_report.generated)]];

    // Tapping a status shows only that one; tapping it again shows all.
    NSMutableArray *statuses = [NSMutableArray array];
    for (HisnStatus s = 0; s < HisnStatusCount; s++) {
        if (part && s >= HisnStatusGeneral && !count[s]) continue;
        HisnRow *r = [HisnRow title:HisnStatusName(s) sub:nil value:HisnNumber(count[s])];
        r.symbol = HisnStatusSymbol(s);
        r.color = HisnStatusColor(s);
        r.checked = _status == s;
        r.tap = ^{
            HisnReportController *page = weakSelf;
            if (!page) return;
            page->_status = page->_status == s ? -1 : s;
            [page update];
        };
        [statuses addObject:r];
    }
    if (!part) {
        HisnRow *bar = [HisnRow title:HisnL(_all ? @"RP_ALL" : @"RP_EXPLOITED") sub:nil value:nil];
        bar.bold = YES;
        bar.bar = HisnBarOf(count);
        [statuses insertObject:bar atIndex:0];
        NSArray<HisnEntry *> *entries = _report.entries;
        HisnRow *years = [HisnRow title:HisnL(@"RP_YEARS") sub:nil value:HisnLatin(HisnYearRange(HisnYears(entries)) ?: @"-")];
        years.symbol = @"calendar";
        years.opens = YES;
        years.tap = ^{ [weakSelf open:[[HisnYearsController alloc] initWithEntries:entries]]; };
        [statuses addObject:years];
    }
    HisnSection *scope = [HisnSection header:nil footer:[notes componentsJoinedByString:@"\n\n"] rows:scopes];
    return @[scope, [HisnSection header:nil footer:nil rows:statuses],
             [HisnSection header:[NSString stringWithFormat:HisnL(@"RP_SHOWN"), HisnNumber((NSInteger)list.count)] footer:nil
                            rows:list.count ? list : @[[HisnRow title:HisnL(@"RP_EMPTY") sub:_query.length && !_given ? HisnL(@"RP_FIXED") : nil value:nil]]]];
}
@end

@implementation HisnYearsController {
    NSArray<HisnYear *> *_years;
}

- (instancetype)initWithEntries:(NSArray<HisnEntry *> *)entries {
    if ((self = [super init])) _years = HisnYears(entries);
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = HisnL(@"RP_YEARS");
}

- (NSArray<HisnSection *> *)sections {
    __weak HisnYearsController *weakSelf = self;
    NSMutableArray *rows = [NSMutableArray array];
    for (HisnYear *y in _years) {
        NSInteger count[HisnStatusCount] = {0};
        for (HisnEntry *e in y.entries) count[e.status]++;
        NSString *name = HisnLatin([NSString stringWithFormat:@"%ld", (long)(y.year ?: HISN_FIRST_YEAR)]);
        if (!y.year) name = [NSString stringWithFormat:HisnL(@"RP_YEARS_BEFORE"), name];
        HisnRow *r = [HisnRow title:name sub:HisnCounts(count) value:HisnNumber((NSInteger)y.entries.count)];
        count[HisnStatusNone] += count[HisnStatusGeneral] + count[HisnStatusDetect]; count[HisnStatusGeneral] = count[HisnStatusDetect] = 0; // the text names only what helps
        r.bar = HisnBarOf(count);
        r.opens = YES;
        r.tap = ^{ [weakSelf open:[[HisnReportController alloc] initWithEntries:y.entries title:name]]; };
        [rows addObject:r];
    }
    return @[[HisnSection header:nil footer:[NSString stringWithFormat:HisnL(@"RP_YEARS_NOTE"), HisnIOS(HisnMonitor.shared.version)] rows:rows]];
}
@end

@implementation HisnEntryController {
    HisnEntry *_entry;
    BOOL _copied;
}

- (instancetype)initWithEntry:(HisnEntry *)entry {
    if ((self = [super init])) _entry = entry;
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = _entry.cveID;
}

- (HisnRow *)status:(HisnStatus)status title:(NSString *)title {
    HisnRow *r = [HisnRow title:title sub:nil value:HisnStatusName(status)];
    r.symbol = HisnStatusSymbol(status);
    r.color = HisnStatusColor(status);
    return r;
}

- (NSArray<HisnRow *> *)warning {
    HisnEntry *e = _entry;
    if (!e.exploited) return @[];
    NSMutableArray *names = [NSMutableArray array], *text = [NSMutableArray arrayWithObject:HisnL(@"VD_EXPLOITED")];
    for (NSString *c in e.campaigns) [names addObject:HisnLatin(@{@"coruna": @"Coruna", @"darksword": @"DarkSword", @"triangulation": @"Operation Triangulation"}[c] ?: c)];
    if (names.count) [text addObject:[NSString stringWithFormat:HisnL(@"VD_CAMPAIGN"), HisnList(names)]];
    HisnRow *r = [HisnRow title:HisnL(@"RP_EXPLOITED") sub:[text componentsJoinedByString:@"\n"] value:nil];
    r.symbol = @"exclamationmark.triangle.fill";
    r.color = UIColor.systemOrangeColor;
    return @[r];
}

// The explanation is put together from facts in the database, so every CVE has one in every language.
- (HisnRow *)fact:(NSString *)caption title:(NSString *)title sub:(NSString *)sub {
    HisnRow *r = [HisnRow title:title sub:sub value:nil];
    r.caption = caption;
    return r;
}

- (NSArray<HisnRow *> *)about {
    HisnEntry *e = _entry;
    NSMutableArray *rows = [NSMutableArray array];
    NSString *part = HisnPartName(e), *of = [e.component componentsSeparatedByString:@" "].firstObject; // "WebKit: WebGL", but only "Safari"
    if (of.length && ![part containsString:of]) part = [NSString stringWithFormat:HisnL(@"COUNT_ITEM"), HisnLatin(of), part];
    NSString *(^more)(NSString *, NSString *) = ^NSString *(NSString *kind, NSString *key) { return HisnExplains(e, kind) ? HisnExplain(kind, key) : nil; };
    [rows addObject:[self fact:HisnL(@"VD_COMPONENT") title:part sub:more(@"part", e.part)]];
    [rows addObject:[HisnRow title:HisnL(@"RP_AREA") sub:nil value:HisnWord(@"area", e.area)]];
    if (HisnShowsBug(e)) [rows addObject:[self fact:HisnL(@"VD_BUG") title:HisnWord(@"bug", e.bug) sub:more(@"bug", e.bug)]];
    [rows addObject:[self fact:HisnL(@"VD_IMPACT") title:HisnWord(@"imp", e.impact) sub:more(@"imp", e.impact)]];
    BOOL said = [e.via isEqual:@"physical"] && [e.impact isEqual:@"Lock screen / physical access"]; // the row above says the same
    if (e.via.length && !said) [rows addObject:[HisnRow title:HisnL(@"VD_VIA") sub:nil value:HisnWord(@"via", e.via)]];
    return rows;
}

- (BOOL)covered {
    for (NSInteger l = 1; l <= HISN_LEVELS; l++) if ([_entry statusAtLevel:l] <= HisnStatusReduced) return YES;
    return NO;
}

- (NSArray<HisnRow *> *)protection {
    HisnEntry *e = _entry;
    if (_planned) return @[];
    HisnRow *now = [self fact:HisnL(@"VD_STATUS") title:HisnStatusName(e.status) sub:nil];
    now.symbol = HisnStatusSymbol(e.status);
    now.color = HisnStatusColor(e.status);
    if (e.status != HisnStatusNone || !self.covered) { // otherwise the levels below say what helps
        NSMutableArray *text = [NSMutableArray arrayWithObject:HisnStatusText(e.status)];
        // These two do not say by themselves that no level helps.
        if (!self.covered && (e.status == HisnStatusGeneral || e.status == HisnStatusDetect)) [text addObject:HisnStatusText(HisnStatusNone)];
        now.sub = [text componentsJoinedByString:@"\n"];
    }
    NSMutableArray *rows = [NSMutableArray arrayWithObject:now];
    for (NSString *key in e.causes) {
        NSString *title = HisnL(HisnTitleKey(key)), *sub = HisnSubKey(key, HisnMonitor.shared.version);
        BOOL allowed = NO; // for a web feature it is "off" that helps
        for (NSUInteger i = 0; i < HisnSwitchCount; i++) allowed |= [HisnSwitches[i].key isEqual:key] && [HisnSwitches[i].group isEqual:@"ADV_ALLOWED"];
        if ([key isEqual:@"web.jit"]) {
            NSString *value = [@"JIT_" stringByAppendingString:[HisnMonitor.shared.policy[key] uppercaseString] ?: @""];
            title = [NSString stringWithFormat:HisnL(@"COUNT_ITEM"), title, HisnL(value)];
            sub = [value stringByAppendingString:@"_HOW"];
        }
        NSString *text = HisnL(sub), *own = [NSString stringWithFormat:@" ?[(（]%@[)）]", e.cveID]; // the title of this page
        text = [text stringByReplacingOccurrencesOfString:own withString:@"" options:NSRegularExpressionSearch range:NSMakeRange(0, text.length)];
        HisnRow *r = [HisnRow title:allowed ? [NSString stringWithFormat:HisnL(@"VD_BY_OFF"), title] : title sub:allowed ? nil : text value:nil];
        r.symbol = HisnIconFor(key);
        r.color = UIColor.secondaryLabelColor;
        [rows addObject:r];
    }
    return rows;
}

- (NSArray<HisnSection *> *)sections {
    HisnEntry *e = _entry;
    NSMutableArray *levels = [NSMutableArray array];
    BOOL general = NO;
    for (NSInteger l = 1; l <= HISN_LEVELS; l++) general |= [e statusAtLevel:l] == HisnStatusGeneral;
    // Where no level covers or hardens, four equal rows would say nothing.
    for (NSInteger l = 1; (self.covered || general) && l <= HISN_LEVELS; l++) [levels addObject:[self status:[e statusAtLevel:l] title:HisnLevelName(l)]];
    // What General hardening means: not under Blocked, Patched or Mitigated, which its "does not count as protection" would
    // seem to deny, and not again where the status row above has it.
    BOOL said = !_planned && e.status == HisnStatusGeneral;
    NSString *note = general && !said && e.status > HisnStatusReduced ? [NSString stringWithFormat:HisnL(@"COUNT_ITEM"), HisnStatusName(HisnStatusGeneral), HisnStatusText(HisnStatusGeneral)] : nil;
    HisnRow *fixed = e.presumed ? [self fact:HisnL(@"VD_FIXED") title:HisnIOS(e.fixedIn) sub:HisnL(@"VD_PRESUMED")] : [HisnRow title:HisnL(@"VD_FIXED") sub:nil value:HisnIOS(e.fixedIn)];

    __weak HisnEntryController *weakSelf = self;
    HisnRow *copy = [HisnRow title:HisnL(_copied ? @"COPIED" : @"VD_COPY") sub:nil value:nil];
    copy.action = YES;
    copy.tap = ^{
        HisnEntryController *page = weakSelf;
        if (!page) return;
        UIPasteboard.generalPasteboard.string = e.cveID;
        page->_copied = YES;
        [page update];
        UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, HisnL(@"COPIED"));
    };
    NSMutableArray *last = [NSMutableArray arrayWithObject:copy];
    if (HISN_SOURCE_URL.length) {
        HisnRow *correct = [HisnRow title:HisnL(@"VD_CORRECT") sub:nil value:nil];
        correct.action = YES;
        correct.tap = ^{ HisnOpenIssue(@"claim", @{@"title": e.cveID, @"cve": e.cveID}); };
        [last addObject:correct];
    }
    NSMutableArray *sections = [NSMutableArray array];
    for (NSArray *rows in @[self.warning, self.protection, levels, [self.about arrayByAddingObject:fixed], last])
        if (rows.count) [sections addObject:[HisnSection header:rows == levels ? HisnL(@"VD_LEVELS") : nil footer:rows == levels ? note : nil rows:rows]];
    return sections;
}
@end
