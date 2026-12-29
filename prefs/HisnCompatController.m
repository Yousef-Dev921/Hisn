#import "HisnUI.h"
#import "HisnProbe.h"

// "Help Improve Hisn": the compatibility report. The whole text is on the page, and nothing leaves the device before the
// person sends it.
@implementation HisnCompatController {
    HisnProbe *_probe;            // its web page stays open while this page is, so that `verify` finds it
    NSArray<NSString *> *_web;   // the answers of the web check; empty: it ran without an answer
    NSDate *_answered;            // when the web check ended; the report must be newer
    int _tries;
    BOOL _probing;
    BOOL _openedMessages;         // the Messages row was tapped; look again when the person is back
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = HisnL(@"CR_TITLE");
}

- (void)appeared {
    [HisnMonitor.shared refresh];
    if (_probing) return;
    if (_web.count > 1) { // the web page still runs; look at the apps that were opened in the meantime
        // Back from Messages: look again however new the last result is.
        if (_openedMessages) [HisnMonitor.shared checkAgain:@"verify"];
        else if (-HisnMonitor.shared.verify.finished.timeIntervalSinceNow > 10 || !HisnMonitor.shared.verify) [HisnMonitor.shared check:@"verify"];
        _openedMessages = NO;
        return;
    }
    [self probe];
}

- (void)probe {
    _probing = YES;
    [_probe stop]; // else the web pages of failed checks pile up, hidden, on this page
    _probe = [HisnProbe new];
    __weak HisnCompatController *weakSelf = self;
    [_probe runIn:self.view done:^(NSArray<NSString *> *lines) {
        HisnCompatController *page = weakSelf;
        if (!page) return;
        // iOS may end the page to get memory, or Settings was in the background: once is no answer yet.
        if (lines.count < 2 && !page->_tries++) { [page probe]; return; }
        page->_web = lines ?: @[];
        page->_probing = NO;
        page->_answered = [NSDate dateWithTimeIntervalSince1970:floor(NSDate.date.timeIntervalSince1970)]; // results carry whole seconds
        [HisnMonitor.shared checkAgain:@"verify"];
        [page update];
    }];
}

- (HisnRow *)part:(NSString *)key done:(BOOL)done hint:(NSString *)hint {
    HisnRow *r = [HisnRow title:HisnL(key) sub:done ? nil : HisnL(hint) value:nil];
    r.symbol = done ? @"checkmark.circle.fill" : @"circle.dashed";
    r.color = done ? UIColor.systemGreenColor : UIColor.systemGrayColor;
    r.spoken = HisnL(done ? @"CR_INCLUDED" : @"CR_NOT_YET");
    return r;
}

// What else is missing: untested versions, problems, and wrong or missing CVEs.
- (HisnSection *)others:(NSString *)report {
    HisnMonitor *m = HisnMonitor.shared;
    __weak HisnCompatController *weakSelf = self;
    HisnRow *(^row)(NSString *, NSString *, UIColor *, dispatch_block_t) = ^(NSString *key, NSString *symbol, UIColor *color, dispatch_block_t tap) {
        HisnRow *r = [HisnRow title:HisnL(key) sub:nil value:nil];
        r.symbol = symbol; r.color = color; r.tile = r.opens = YES; r.tap = tap;
        return r;
    };
    NSMutableArray *rows = [NSMutableArray arrayWithObject:row(@"AB_SUPPORTED", @"phone.check", UIColor.systemBlueColor, ^{ [weakSelf open:HisnVersionsPage()]; })];
    if (HISN_SOURCE_URL.length) {
        NSMutableDictionary *fields = [@{@"device": [NSString stringWithFormat:@"%@, iOS %@", m.model, m.version]} mutableCopy];
        if (report) fields[@"report"] = report;
        [rows addObject:row(@"CR_PROBLEM", @"bubble.again", UIColor.systemRedColor, ^{ HisnOpenIssue(@"problem", fields); })];
        [rows addObject:row(@"CR_FLAW", @"bug", UIColor.systemOrangeColor, ^{ HisnOpenIssue(@"claim", @{}); })];
    }
    return [HisnSection header:HisnL(@"CR_MORE") footer:nil rows:rows];
}

// Why this report would not count, or not confirm the version: the rules of tests/compat/reports.py. Nothing is disabled.
- (NSArray<HisnRow *> *)warnings {
    HisnMonitor *m = HisnMonitor.shared;
    NSMutableArray<NSString *> *texts = [NSMutableArray array];
    if (m.state == HisnStateStoppedItself) [texts addObject:HisnL(@"CR_STOPPED")];
    else if (m.state == HisnStateMissing) [texts addObject:HisnL(@"CR_MISSING")];
    else if (m.state == HisnStateSafeMode || m.state == HisnStateKilled || m.state == HisnStateOff) [texts addObject:HisnL(@"CR_OFF")];
    else {
        if (HisnWeakerThanLevel1(m.store.policy)) [texts addObject:HisnL(@"CR_WEAKER")];
        if (m.verify.rebootFor.count) [texts addObject:HisnL(@"CR_REBOOT")];
    }
    NSMutableArray *rows = [NSMutableArray array];
    for (NSString *t in texts) {
        HisnRow *r = [HisnRow title:t sub:nil value:nil];
        r.symbol = @"exclamationmark.triangle.fill"; r.color = UIColor.systemOrangeColor;
        [rows addObject:r];
    }
    return rows;
}

- (NSArray<HisnSection *> *)sections {
    HisnMonitor *m = HisnMonitor.shared;
    __weak HisnCompatController *weakSelf = self;
    HisnRow *head = [HisnRow title:HisnSupportTitle(m.support) sub:HisnL(m.confirmed ? @"CR_ABOUT_OK" : @"CR_ABOUT_NEW") value:nil];
    head.big = YES; head.symbol = @"summary"; head.color = UIColor.systemTealColor;
    HisnSection *top = [HisnSection header:nil footer:nil rows:[@[head] arrayByAddingObjectsFromArray:[self warnings]]];

    BOOL early = _probing || !_answered || (m.verify && [m.verify.finished compare:_answered] == NSOrderedAscending);
    // Never while the web page runs, also after a failed check: the report would be sent without it.
    NSString *text = _probing || (early && ![m errorFor:@"verify"]) ? nil : [m reportWith:_web];
    HisnSection *others = [self others:text];
    if (!text) {
        NSString *error = [m errorFor:@"verify"];
        BOOL waiting = _probing || !_answered || [m isChecking:@"verify"];
        HisnRow *row = [HisnRow title:HisnL(waiting ? @"CR_WAIT" : @"CHECK_NOW") sub:waiting || !error ? nil : HisnL(error) value:nil];
        row.spinning = waiting;
        row.action = !waiting;
        if (!waiting) row.tap = ^{ [m check:@"verify"]; [weakSelf update]; };
        return @[top, [HisnSection header:nil footer:nil rows:@[row]], others];
    }
    BOOL pages = NO, messages = NO, closed = NO;
    for (NSString *l in m.verify.report) {
        BOOL seen = NO; // the same words as SEEN in tests/compat/reports.py
        for (NSString *result in @[@"active", @"native_lockdown", @"partial", @"not_loaded", @"rwx", @"rwx_unknown", @"unknown"]) seen |= [l containsString:[NSString stringWithFormat:@" %@=", result]];
        if ([l hasPrefix:@"pages "]) pages = seen;
        if ([l hasPrefix:@"messages "]) {
            messages = seen;
            // Not running: opening it is enough. With old settings it has to be closed first.
            closed = [l isEqualToString:@"messages none"] || ([l containsString:@" not_started="] && ![l containsString:@" outdated="]);
        }
    }
    HisnRow *msg = [self part:@"CR_MESSAGES" done:messages hint:closed ? @"CR_MESSAGES_OPEN" : @"CR_MESSAGES_HINT"];
    if (closed && !messages) {
        msg.action = msg.opens = YES;
        msg.tap = ^{
            HisnCompatController *page = weakSelf;
            if (!page) return;
            page->_openedMessages = YES;
            [UIApplication.sharedApplication openURL:[NSURL URLWithString:@"messages://"] options:@{} completionHandler:nil];
        };
    }
    NSArray *parts = @[[self part:@"CR_WEB" done:pages && _web.count > 1 hint:@"CR_WEB_HINT"], msg];

    NSMutableArray *send = [NSMutableArray array];
    if (HISN_SOURCE_URL.length) {
        HisnRow *github = [HisnRow title:HisnL(@"CR_GITHUB") sub:nil value:nil];
        github.action = YES;
        NSDictionary *fields = @{@"title": [NSString stringWithFormat:@"Compatibility: iOS %@, %@", m.version, m.model], @"report": text};
        github.tap = ^{ HisnOpenIssue(@"version", fields); };
        [send addObject:github];
    }
    HisnRow *share = [HisnRow title:HisnL(@"CR_SHARE") sub:nil value:nil];
    share.action = YES;
    NSInteger place = (NSInteger)send.count;
    share.tap = ^{
        HisnCompatController *page = weakSelf;
        if (!page) return;
        UIActivityViewController *c = [[UIActivityViewController alloc] initWithActivityItems:@[text] applicationActivities:nil];
        UITableViewCell *cell = [page.table cellForRowAtIndexPath:[NSIndexPath indexPathForRow:place inSection:2]];
        c.popoverPresentationController.sourceView = cell ?: page.view; // an iPad needs a place for it
        c.popoverPresentationController.sourceRect = (cell ?: page.view).bounds;
        [page presentViewController:c animated:YES completion:nil];
    };
    [send addObject:share];
    HisnRow *all = [HisnRow title:HisnLatin(text) sub:nil value:nil];
    all.code = YES;
    return @[top, [HisnSection header:HisnL(@"CR_PARTS") footer:nil rows:parts],
             [HisnSection header:nil footer:HISN_SOURCE_URL.length ? [NSString stringWithFormat:@"%@\n%@", HisnL(@"CR_GITHUB_NOTE"), [NSString stringWithFormat:HisnL(@"CR_NO_ACCOUNT"), HisnLatin(@"@" HISN_DEVELOPER)]] : nil rows:send],
             others,
             [HisnSection header:HisnL(@"CR_TEXT") footer:HisnL(@"CR_NOTE") rows:@[all]]];
}
@end
