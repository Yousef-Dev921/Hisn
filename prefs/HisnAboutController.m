#import "HisnUI.h"

@implementation HisnAboutController {
    HisnReport *_report;
    BOOL _loaded;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = HisnL(@"ABOUT");
    __weak HisnAboutController *weakSelf = self;
    [self loadReport:^(HisnReport *r) {
        HisnAboutController *page = weakSelf;
        if (!page) return;
        page->_report = r;
        page->_loaded = YES;
        [page update];
    }];
}

// The last line of the page, in the middle.
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    UILabel *l = (UILabel *)self.table.tableFooterView;
    CGFloat height = ceil([UIFont preferredFontForTextStyle:UIFontTextStyleBody].lineHeight) + 44;
    if (l && l.frame.size.width == self.table.bounds.size.width && l.frame.size.height == height) return;
    l = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.table.bounds.size.width, height)];
    l.text = HisnL(@"AB_MADE");
    l.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    l.textColor = UIColor.secondaryLabelColor;
    l.textAlignment = NSTextAlignmentCenter;
    l.adjustsFontSizeToFitWidth = YES;
    self.table.tableFooterView = l;
}

- (HisnRow *)icon:(NSString *)symbol color:(UIColor *)color title:(NSString *)key value:(NSString *)value {
    HisnRow *r = [HisnRow title:HisnL(key) sub:nil value:value];
    r.symbol = symbol; r.color = color; r.tile = YES;
    return r;
}

- (HisnRow *)icon:(NSString *)symbol color:(UIColor *)color title:(NSString *)key sections:(NSArray<HisnSection *> *)sections {
    __weak HisnAboutController *weakSelf = self;
    HisnRow *r = [self icon:symbol color:color title:key value:nil];
    r.opens = YES;
    r.tap = ^{ [weakSelf open:[[HisnFixedController alloc] initWithTitle:HisnL(key) sections:sections]]; };
    return r;
}

static void openAddress(NSString *address) { [UIApplication.sharedApplication openURL:[NSURL URLWithString:address] options:@{} completionHandler:nil]; }

- (NSArray<HisnSection *> *)sections {
    NSBundle *b = [NSBundle bundleForClass:self.class];
    NSString *wait = _loaded ? @"-" : @"…";
    HisnRow *head = [HisnRow title:HisnL(@"AB_NAME") sub:[NSString stringWithFormat:@"%@\n%@ %@", HisnL(@"AB_TAGLINE"), HisnL(@"AB_VERSION"), HisnLatin(HisnText(b.infoDictionary[@"CFBundleShortVersionString"]) ?: @"-")] value:nil];
    head.big = head.tile = YES; head.symbol = @"fort"; head.color = [UIColor colorWithRed:0.04 green:0.43 blue:0.43 alpha:1]; // as on the package's own icon

    HisnRow *(^text)(NSString *) = ^(NSString *key) { return [HisnRow title:HisnL(key) sub:nil value:nil]; };
    NSArray *limits = @[[HisnSection header:nil footer:nil rows:@[text(@"AB_LIMITS_BODY")]],
                        [HisnSection header:HisnL(@"AB_DATA") footer:nil rows:@[text(@"AB_DATA_BODY")]],
                        [HisnSection header:HisnL(@"AB_TESTED") footer:nil rows:@[[HisnRow title:HisnLatin(@"iPhone 14, iOS 16.5") sub:nil value:nil]]]];
    HisnRow *data = [self icon:@"data" color:UIColor.systemOrangeColor title:@"AB_FLAWS" value:_report ? HisnNumber((NSInteger)_report.total) : wait];
    if (_report.generated) data.sub = [NSString stringWithFormat:HisnL(@"AB_UPDATED"), HisnDay(_report.generated)];
    HisnRow *developer = [self icon:@"x" color:UIColor.blackColor title:@"AB_DEVELOPER" value:HisnLatin(@"@" HISN_DEVELOPER)];
    developer.opens = YES;
    developer.tap = ^{ openAddress(@"https://x.com/" HISN_DEVELOPER); };
    NSMutableArray *people = [NSMutableArray arrayWithObject:developer];
    if (HISN_SOURCE_URL.length) {
        HisnRow *source = [self icon:@"code" color:UIColor.systemIndigoColor title:@"AB_SOURCE" value:nil];
        source.opens = YES;
        source.tap = ^{ openAddress(HISN_SOURCE_URL); };
        [people addObject:source];
    }
    NSMutableArray *more = [NSMutableArray arrayWithObject:[self icon:@"fort.info" color:UIColor.systemGrayColor title:@"AB_DETAILS" sections:limits]];
    NSString *license = [NSString stringWithContentsOfFile:[b pathForResource:@"LICENSE" ofType:nil] ?: @"" encoding:NSUTF8StringEncoding error:NULL];
    if (license) {
        HisnRow *all = [HisnRow title:license sub:nil value:nil];
        all.code = YES;
        [more addObject:[self icon:@"license" color:UIColor.systemGrayColor title:@"AB_LICENSE" sections:@[[HisnSection header:nil footer:nil rows:@[all]]]]];
    }
    __weak HisnAboutController *weakSelf = self;
    HisnRow *supported = [self icon:@"phone.check" color:UIColor.systemBlueColor title:@"AB_SUPPORTED" value:nil];
    supported.opens = YES;
    supported.tap = ^{ [weakSelf open:HisnVersionsPage()]; };
    return @[[HisnSection header:nil footer:nil rows:@[head]],
             [HisnSection header:nil footer:nil rows:@[
                 supported, data, [self icon:@"calendar" color:UIColor.systemRedColor title:@"AB_YEARS" value:_report.years ? HisnLatin(_report.years) : wait]]],
             [HisnSection header:nil footer:nil rows:people], [HisnSection header:nil footer:nil rows:more]];
}
@end
