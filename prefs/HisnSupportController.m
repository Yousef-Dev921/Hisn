#import "HisnUI.h"

// "Hisn on Your iOS": whether this version is confirmed, what differs on it, what to do when something breaks and how to
// help confirm it. And "Supported iOS Versions", the same for each processor group.

NSString *HisnSupportTitle(HSupport *s) {
    switch (s.state) {
        case HSupportOutside: return HisnL(@"SP_OUTSIDE");
        case HSupportBeta: return HisnL(@"SP_BETA");
        case HSupportProblem: return HisnL(@"SP_PROBLEM");
        case HSupportTested:
        case HSupportReported: return HisnL(@"SP_CONFIRMED");
        case HSupportOlder: return [NSString stringWithFormat:HisnL(@"SP_OLDER"), HisnLatin(s.older)];
        case HSupportUnconfirmed: break;
    }
    return HisnL(@"SP_UNCONFIRMED");
}

NSString *HisnSupportBody(HSupport *s) {
    switch (s.state) {
        case HSupportOutside: return HisnL(@"SP_OUTSIDE_B");
        case HSupportBeta: return HisnL(@"SP_BETA_B");
        case HSupportProblem: return s.tested ? [NSString stringWithFormat:@"%@\n%@", HisnL(@"SP_TESTED_B"), HisnL(@"SP_PROBLEM_B")] : HisnL(@"SP_PROBLEM_B");
        case HSupportTested: return HisnL(@"SP_TESTED_B");
        case HSupportReported: return HisnL(@"SP_REPORTED_B");
        case HSupportOlder:
        case HSupportUnconfirmed: break;
    }
    return nil;
}

static NSString *chipName(HChip chip) { return HisnL(@[@"CHIP_A11", @"CHIP_A13", @"CHIP_NEW"][(NSUInteger)chip]); }

PSViewController *HisnVersionsPage(void) {
    HisnMonitor *m = HisnMonitor.shared;
    NSMutableArray *rows = [NSMutableArray array];
    for (NSInteger chip = HChipA11; chip <= HChipNewer; chip++) {
        NSMutableArray *ranges = [NSMutableArray array];
        for (NSString *range in HSupportRanges(chip)) [ranges addObject:HisnIOS(range)];
        NSArray *known = [m confirmedFor:chip];
        NSString *sub = HisnList(ranges);
        NSArray *problems = [m problemsFor:chip];
        if (problems.count) sub = [sub stringByAppendingFormat:@"\n%@", [NSString stringWithFormat:HisnL(@"SP_PROBLEM_ON"), HisnLatin([problems componentsJoinedByString:@", "])]];
        HisnRow *r = [HisnRow title:chipName(chip) sub:sub
                              value:known.count ? [NSString stringWithFormat:HisnL(@"SP_CONFIRMED_ON"), HisnLatin([known componentsJoinedByString:@", "])] : HisnL(@"SP_NOT_CONFIRMED")];
        r.checked = chip == m.chip;
        [rows addObject:r];
    }
    return [[HisnFixedController alloc] initWithTitle:HisnL(@"AB_SUPPORTED") sections:@[[HisnSection header:nil footer:HisnL(@"SP_OTHERS_NOTE") rows:rows]]];
}

@implementation HisnSupportController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = HisnL(@"SP_TITLE");
}

- (void)appeared {
    HisnMonitor *m = HisnMonitor.shared;
    [m refresh];
    if (m.state >= HisnStateChecking && -m.verify.finished.timeIntervalSinceNow > 10) [m check:@"verify"]; // for "On your device now"
}

- (HisnRow *)head {
    HisnMonitor *m = HisnMonitor.shared;
    HSupport *s = m.support;
    NSMutableArray *lines = [NSMutableArray array];
    if (HisnSupportBody(s)) [lines addObject:HisnSupportBody(s)];
    // Continues the heading, so it stands before the line about the device.
    if (s.state == HSupportUnconfirmed && !s.chipConfirmed) [lines addObject:HisnL(@"SP_NO_CHIP")];
    [lines addObject:[NSString stringWithFormat:HisnL(@"SP_DEVICE"), HisnIOS(m.version), chipName(m.chip)]];
    if (s.level && m.store.level > s.level) [lines addObject:[NSString stringWithFormat:HisnL(@"SP_LEVEL"), HisnNumber(s.level)]];
    if (m.otherJailbreak) [lines addObject:HisnL(@"SP_JAILBREAK")];
    HisnRow *r = [HisnRow title:HisnSupportTitle(s) sub:[lines componentsJoinedByString:@"\n"] value:nil];
    r.big = YES;
    r.symbol = s.confirmed ? @"fort.check" : s.state == HSupportProblem ? @"fort.warn" : @"fort";
    r.color = s.confirmed ? UIColor.systemGreenColor : s.state == HSupportProblem ? UIColor.systemOrangeColor : UIColor.systemGrayColor;
    return r;
}

// Only the protections that are not as on most versions; computed, so it holds for a version that nobody has tried.
- (HisnSection *)differences {
    HisnMonitor *m = HisnMonitor.shared;
    NSMutableArray *rows = [NSMutableArray array];
    BOOL notNeeded = NO;
    for (NSArray<NSString *> *line in HisnExceptions(m.version, HAirDropCanAsk())) {
        [rows addObject:[HisnRow title:HisnL(line[0]) sub:line[2].length ? HisnL(line[2]) : nil value:HisnL(line[1])]];
        notNeeded |= [line[1] isEqual:@"SP_NOT_NEEDED"];
    }
    if (!rows.count) return nil;
    NSMutableArray *footer = [NSMutableArray array];
    if (notNeeded) [footer addObject:HisnL(@"SP_NOT_NEEDED_NOTE")];
    if (!m.confirmed && !m.support.tested) [footer addObject:HisnL(@"SP_FROM_CODE")];
    return [HisnSection header:HisnL(@"SP_DIFFERS") footer:footer.count ? [footer componentsJoinedByString:@"\n"] : nil rows:rows];
}

- (HisnSection *)broken {
    NSArray *texts = @[HisnL(@"SP_BROKEN_1"), HisnL(@"SP_BROKEN_2"), [NSString stringWithFormat:HisnL(@"SP_BROKEN_3"), HisnLatin(@"sudo hisnctl disable")], HisnL(@"SP_BROKEN_4")];
    NSMutableArray *rows = [NSMutableArray array];
    for (NSString *t in texts) [rows addObject:[HisnRow title:t sub:nil value:nil]];
    return [HisnSection header:HisnL(@"SP_BROKEN") footer:HisnL(@"SP_BROKEN_NOTE") rows:rows];
}

- (HisnSection *)steps {
    HSupport *s = HisnMonitor.shared.support;
    __weak HisnSupportController *weakSelf = self;
    HisnRow *update = [HisnRow title:HisnL(@"SP_STEP_1") sub:nil value:nil];
    if (HISN_SOURCE_URL.length) {
        update.opens = YES;
        update.tap = ^{ [UIApplication.sharedApplication openURL:[NSURL URLWithString:HISN_SOURCE_URL @"/releases/latest"] options:@{} completionHandler:nil]; };
    }
    HisnRow *use = [HisnRow title:HisnL(@"SP_STEP_2") sub:nil value:nil];
    HisnRow *send = [HisnRow title:HisnL(@"SP_STEP_3") sub:nil value:nil];
    send.action = YES;
    send.tap = ^{ [weakSelf open:[HisnCompatController new]]; };
    // No report confirms a beta, a version outside the range or one with a reported problem, so nothing is promised there.
    BOOL counts = s.state != HSupportOutside && s.state != HSupportBeta && s.state != HSupportProblem;
    return [HisnSection header:HisnL(@"SP_STEPS") footer:counts ? HisnL(@"SP_STEPS_NOTE") : nil rows:@[update, use, send]];
}

- (NSArray<HisnSection *> *)sections {
    HisnMonitor *m = HisnMonitor.shared;
    __weak HisnSupportController *weakSelf = self;
    HisnRow *now = [HisnRow title:HisnL(@"SP_NOW") sub:nil value:HisnL(HisnStateTitleKey(m.state))];
    NSMutableArray *all = [NSMutableArray arrayWithObjects:[HisnSection header:nil footer:m.chip == HChipA11 ? nil : HisnL(@"SP_SHARED") rows:@[[self head]]], [HisnSection header:nil footer:HisnL(@"SP_NOW_NOTE") rows:@[now]], nil];
    HisnSection *differences = [self differences];
    if (differences) [all addObject:differences];
    [all addObject:[self broken]];
    if (!m.confirmed) [all addObject:[self steps]];
    HisnRow *others = [HisnRow title:HisnL(@"AB_SUPPORTED") sub:nil value:nil];
    others.opens = YES;
    others.tap = ^{ [weakSelf open:HisnVersionsPage()]; };
    [all addObject:[HisnSection header:nil footer:nil rows:@[others]]];
    return all;
}
@end
