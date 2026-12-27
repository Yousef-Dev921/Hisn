#import "HisnUI.h"
#import "HisnSetup.h"

// Everything the pages share. The pages keep it alive; it knows none of them.
@interface HisnSetupFlow : NSObject
@property (nonatomic, strong) HisnSetup *setup;
@property (nonatomic, copy) void (^saved)(BOOL ok);
@property (nonatomic, strong) dispatch_queue_t queue;
@property (nonatomic, strong) id database;            // only used on `queue`
@property (nonatomic, copy) NSString *version;
@property (nonatomic) HLib possible;                  // a setting can be used unless WebKit's function for it is missing here
@property (nonatomic, copy) NSDictionary *before;     // the settings when the questions began
@property (nonatomic) BOOL known;                     // they were a choice of this user, so they may be shown as answers
@end

@implementation HisnSetupFlow
// The CVEs whose status is better under `b`, with that status; and all CVEs under both. nil: no usable database.
- (void)compare:(NSDictionary *)a with:(NSDictionary *)b then:(void (^)(NSArray<HisnEntry *> *better, HisnReport *was, HisnReport *is))use {
    dispatch_async(self.queue, ^{
        HisnReport *was, *is;
        NSMutableArray *better;
        @autoreleasepool {
            if (!self.database) self.database = [HisnMonitor.shared database];
            was = [HisnReport reportWithDatabase:self.database version:self.version policy:a installed:self.possible];
            is = [HisnReport reportWithDatabase:self.database version:self.version policy:b installed:self.possible];
            if (is && !is.tooOld && was.entries.count == is.entries.count) { // the same CVEs in the same order
                better = [NSMutableArray array];
                [is.entries enumerateObjectsUsingBlock:^(HisnEntry *e, NSUInteger i, BOOL *__unused stop) { if (e.status <= HisnStatusReduced && e.status < was.entries[i].status) [better addObject:e]; }];
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{ use(better, was, is); });
    });
}
@end

static NSInteger count(NSArray<HisnEntry *> *entries, HisnStatus status) {
    NSInteger n = 0;
    for (HisnEntry *e in entries) n += e.status == status;
    return n;
}

// A page with one or two large buttons that stay at the bottom, as in Apple's own first-start pages.
@interface HisnSetupPage : HisnPage
@property (nonatomic, strong) HisnSetupFlow *flow;
- (void)button:(NSString *)title filled:(BOOL)filled action:(void (^)(void))action;
- (void)go;                                            // the next question without an answer, or the result
- (void)close:(BOOL)confirmed;
@end
@interface HisnSetupWelcome : HisnSetupPage
@end
@interface HisnSetupQuestion : HisnSetupPage
@property (nonatomic, strong) HisnQuestion *question;
@end
@interface HisnSetupResult : HisnSetupPage
@end

@implementation HisnSetupPage {
    UIStackView *_buttons;
    UIVisualEffectView *_bar;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    __weak HisnSetupPage *weakSelf = self;
    self.navigationItem.backButtonDisplayMode = UINavigationItemBackButtonDisplayModeMinimal;
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemClose target:nil action:nil];
    self.navigationItem.rightBarButtonItem.primaryAction = [UIAction actionWithTitle:@"" image:[UIImage systemImageNamed:@"xmark.circle.fill"] identifier:nil handler:^(UIAction *__unused a) { [weakSelf close:NO]; }];
    self.navigationItem.rightBarButtonItem.tintColor = UIColor.systemGray2Color;
    self.navigationItem.rightBarButtonItem.accessibilityLabel = HisnL(@"SU_CLOSE");
}

- (void)button:(NSString *)title filled:(BOOL)filled action:(void (^)(void))action {
    if (!_bar) {
        _bar = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemChromeMaterial]];
        _buttons = [UIStackView new];
        _buttons.axis = UILayoutConstraintAxisVertical;
        _buttons.spacing = 4;
        _bar.translatesAutoresizingMaskIntoConstraints = _buttons.translatesAutoresizingMaskIntoConstraints = NO;
        [self.view addSubview:_bar];
        [_bar.contentView addSubview:_buttons];
        UILayoutGuide *readable = self.view.readableContentGuide;
        [NSLayoutConstraint activateConstraints:@[[_bar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor], [_bar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
            [_bar.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor], [_buttons.topAnchor constraintEqualToAnchor:_bar.topAnchor constant:12],
            [_buttons.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-8],
            [_buttons.leadingAnchor constraintEqualToAnchor:readable.leadingAnchor constant:4], [_buttons.trailingAnchor constraintEqualToAnchor:readable.trailingAnchor constant:-4]]];
    }
    UIButtonConfiguration *look = filled ? UIButtonConfiguration.filledButtonConfiguration : UIButtonConfiguration.plainButtonConfiguration;
    look.attributedTitle = [[NSAttributedString alloc] initWithString:title attributes:@{NSFontAttributeName: [UIFont preferredFontForTextStyle:filled ? UIFontTextStyleHeadline : UIFontTextStyleBody]}];
    look.buttonSize = UIButtonConfigurationSizeLarge;
    look.cornerStyle = UIButtonConfigurationCornerStyleLarge;
    look.titleAlignment = UIButtonConfigurationTitleAlignmentCenter;
    [_buttons addArrangedSubview:[UIButton buttonWithConfiguration:look primaryAction:[UIAction actionWithHandler:^(UIAction *__unused a) { action(); }]]];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat inset = MAX(0, _bar.bounds.size.height - self.view.safeAreaInsets.bottom) + (_bar ? 8 : 0);
    if (fabs(self.table.contentInset.bottom - inset) > 0.5) {
        self.table.contentInset = UIEdgeInsetsMake(0, 0, inset, 0);
        self.table.verticalScrollIndicatorInsets = self.table.contentInset;
    }
}

- (void)show:(HisnSetupPage *)page {
    page.flow = self.flow;
    [self.navigationController pushViewController:page animated:YES];
}

- (void)go {
    HisnSetup *setup = self.flow.setup;
    for (HisnQuestion *q in setup.questions) {
        if ([setup given:q]) continue;
        HisnSetupQuestion *page = [HisnSetupQuestion new];
        page.question = q;
        [self show:page];
        return;
    }
    for (UIViewController *page in self.navigationController.viewControllers) // an answer was changed there
        if ([page isKindOfClass:HisnSetupResult.class]) { [self.navigationController popToViewController:page animated:YES]; return; }
    [self show:[HisnSetupResult new]];
}

- (void)close:(BOOL)confirmed {
    HisnStore *store = HisnMonitor.shared.store;
    BOOL ok = confirmed ? [store usePolicy:self.flow.setup.policy] : [store rememberSetup];
    void (^saved)(BOOL) = self.flow.saved;
    [self dismissViewControllerAnimated:YES completion:^{ if (confirmed) saved(ok); }];
}
@end

@implementation HisnSetupWelcome

- (void)viewDidLoad {
    [super viewDidLoad];
    __weak HisnSetupWelcome *weakSelf = self;
    [self button:HisnL(@"SU_START") filled:YES action:^{ [weakSelf go]; }];
    [self button:HisnL(@"SU_SKIP") filled:NO action:^{ [weakSelf close:NO]; }];
}

- (NSArray<HisnSection *> *)sections {
    HisnRow *head = [HisnRow title:HisnL(@"SU_WELCOME") sub:HisnL(@"SU_WELCOME_SUB") value:nil];
    head.big = YES; head.symbol = @"setup"; head.color = UIColor.systemBlueColor;
    NSArray *points = @[@[@"SU_POINT_1", @"clock", UIColor.systemBlueColor], @[@"SU_POINT_2", @"confirm", UIColor.systemGreenColor], @[@"SU_POINT_3", @"undo", UIColor.systemOrangeColor]];
    NSMutableArray *rows = [NSMutableArray array];
    for (NSArray *p in points) {
        HisnRow *r = [HisnRow title:HisnL(p[0]) sub:nil value:nil];
        r.symbol = p[1]; r.color = p[2]; r.tile = YES;
        [rows addObject:r];
    }
    NSString *level = HisnLevelName(HisnMonitor.shared.store.level);
    return @[[HisnSection header:nil footer:nil rows:@[head]], [HisnSection header:nil footer:[NSString stringWithFormat:HisnL(@"SU_SKIP_NOTE"), level] rows:rows]];
}
@end

@implementation HisnSetupQuestion {
    NSArray<HisnEntry *> *_better; // what the stronger answer closes or makes harder
    UIProgressView *_progress;
    BOOL _loaded, _moving;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    _progress = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleBar];
    _progress.translatesAutoresizingMaskIntoConstraints = NO;
    _progress.isAccessibilityElement = NO; // the title says it
    [self.view addSubview:_progress];
    [NSLayoutConstraint activateConstraints:@[[_progress.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [_progress.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor], [_progress.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]]];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    HisnSetup *setup = self.flow.setup;
    NSUInteger n = [setup.questions indexOfObject:_question], all = setup.questions.count;
    _moving = NO;
    if (n == NSNotFound) return;
    self.title = [NSString stringWithFormat:HisnL(@"SU_STEP"), HisnNumber((NSInteger)n + 1)]; // not "of 8": an answer can make some questions unnecessary
    _progress.progress = (float)n / (float)all;
    if (!_question.strong.count) return;
    __weak HisnSetupQuestion *weakSelf = self;
    [self.flow compare:[setup policyWith:_question strong:NO] with:[setup policyWith:_question strong:YES] then:^(NSArray<HisnEntry *> *better, HisnReport *__unused was, HisnReport *__unused is) {
        HisnSetupQuestion *page = weakSelf;
        if (!page) return;
        page->_better = better;
        page->_loaded = YES;
        [page update];
    }];
}

- (void)answer:(BOOL)strong {
    if (_moving) return; // a second tap while the next page comes
    _moving = YES;
    [self.flow.setup answer:_question strong:strong];
    self.navigationController.modalInPresentation = YES; // a pull does not throw the answers away; the X does
    [[UISelectionFeedbackGenerator new] selectionChanged];
    [self update]; // shows the choice for a moment
    __weak HisnSetupQuestion *weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 200 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ [weakSelf go]; });
}

- (NSArray<HisnSection *> *)sections {
    __weak HisnSetupQuestion *weakSelf = self;
    HisnQuestion *q = _question;
    HisnSetup *setup = self.flow.setup;
    NSString *key = [@"SU_" stringByAppendingString:q.key];
    HisnRow *head = [HisnRow title:HisnL(key) sub:HisnL([key stringByAppendingString:@"_SUB"]) value:nil];
    head.big = YES; head.symbol = q.symbol; head.color = UIColor.systemBlueColor;
    NSMutableArray *sections = [NSMutableArray arrayWithObject:[HisnSection header:nil footer:nil rows:@[head]]];
    NSNumber *now = [setup given:q] || self.flow.known ? [setup answerTo:q] : nil;
    for (int i = 0; i < 2; i++) {
        BOOL yes = i == 0, strong = yes == q.strongIsYes;
        HisnRow *r = [HisnRow title:HisnL(yes ? @"YES" : @"NO") sub:HisnL([key stringByAppendingString:yes ? @"_YES" : @"_NO"]) value:nil];
        r.bold = r.radio = YES;
        r.checked = now && now.boolValue == strong;
        if (q.strong.count && strong == [setup suggestionFor:q]) r.note = HisnL(@"SU_UNSURE");
        r.tap = ^{ [weakSelf answer:strong]; };
        NSMutableArray *rows = [NSMutableArray arrayWithObject:r];
        if (strong && q.strong.count && (!_loaded || _better.count)) {
            NSInteger exploited = 0;
            for (HisnEntry *e in _better) exploited += e.exploited;
            HisnRow *flaws = [HisnRow title:_loaded ? [NSString stringWithFormat:HisnL(@"SU_MORE"), HisnNumber((NSInteger)_better.count)] : @"…" sub:exploited ? [NSString stringWithFormat:HisnL(@"LV_EXPLOITED"), HisnNumber(exploited)] : nil value:nil];
            flaws.symbol = @"fort.check"; flaws.color = UIColor.systemGreenColor;
            if (_better.count) {
                NSArray *entries = _better;
                flaws.opens = YES;
                flaws.tap = ^{ HisnReportController *list = [[HisnReportController alloc] initWithEntries:entries title:HisnL(@"SU_FLAWS")]; list.planned = YES; [weakSelf open:list]; };
            }
            [rows addObject:flaws];
        }
        [sections addObject:[HisnSection header:nil footer:nil rows:rows]];
    }
    return sections;
}
@end

@implementation HisnSetupResult {
    HisnReport *_was, *_is;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    __weak HisnSetupResult *weakSelf = self;
    [self button:HisnL(@"SU_USE") filled:YES action:^{ [weakSelf close:YES]; }];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    __weak HisnSetupResult *weakSelf = self;
    [self.flow compare:self.flow.before with:self.flow.setup.policy then:^(NSArray *better, HisnReport *was, HisnReport *is) {
        HisnSetupResult *page = weakSelf;
        if (!page || !better) return;
        page->_was = was;
        page->_is = is;
        [page update];
    }];
}

- (NSArray<HisnSection *> *)sections {
    __weak HisnSetupResult *weakSelf = self;
    HisnSetup *setup = self.flow.setup;
    NSDictionary *policy = setup.policy, *level = HLevelDefaults(HisnNearestLevel(policy));
    NSString *name = HisnLevelName(HisnNearestLevel(policy));
    for (NSString *k in HisnChoiceKeys()) if (![policy[k] isEqual:level[k]]) { name = [NSString stringWithFormat:HisnL(@"LEVEL_CUSTOM"), name]; break; }
    NSString *next = HisnL(@"SU_RESULT_SUB");
    if (HisnMonitor.shared.state <= HisnStateKilled) next = [NSString stringWithFormat:@"%@\n%@", HisnL(@"RP_OFF"), next];
    HisnRow *head = [HisnRow title:[NSString stringWithFormat:HisnL(@"SU_RESULT"), name] sub:next value:nil];
    head.big = YES; head.symbol = @"fort.check"; head.color = UIColor.systemGreenColor;
    NSMutableArray *sections = [NSMutableArray arrayWithObject:[HisnSection header:nil footer:nil rows:@[head]]];
    if (_is) {
        NSMutableArray *rows = [NSMutableArray array];
        for (HisnStatus s = HisnStatusBlocked; s <= HisnStatusReduced; s++) {
            HisnRow *r = [HisnRow title:HisnStatusName(s) sub:[NSString stringWithFormat:HisnL(@"SU_NOW"), HisnNumber(count(_was.entries, s))] value:HisnNumber(count(_is.entries, s))];
            r.symbol = HisnStatusSymbol(s); r.color = HisnStatusColor(s);
            [rows addObject:r];
        }
        [sections addObject:[HisnSection header:HisnL(@"REPORT") footer:nil rows:rows]];
    }
    NSMutableArray *answers = [NSMutableArray array];
    for (HisnQuestion *q in setup.questions) {
        BOOL yes = [setup answerTo:q].boolValue == q.strongIsYes;
        HisnRow *r = [HisnRow title:HisnL([@"SU_" stringByAppendingString:q.key]) sub:nil value:HisnL(yes ? @"YES" : @"NO")];
        r.opens = YES;
        r.tap = ^{
            HisnSetupQuestion *page = [HisnSetupQuestion new];
            page.question = q;
            [weakSelf show:page];
        };
        [answers addObject:r];
    }
    [sections addObject:[HisnSection header:HisnL(@"SU_ANSWERS") footer:nil rows:answers]];
    return sections;
}
@end

@interface HisnSetupNavigation : UINavigationController <UIAdaptivePresentationControllerDelegate>
@end
@implementation HisnSetupNavigation
- (void)presentationControllerDidDismiss:(UIPresentationController *)__unused c { [HisnMonitor.shared.store rememberSetup]; } // pulled down
@end

void HisnPresentSetup(HisnPage *from, void (^saved)(BOOL)) {
    HisnMonitor *m = HisnMonitor.shared;
    HisnSetupFlow *flow = [HisnSetupFlow new];
    flow.before = m.store.policy;
    flow.known = m.store.usedSetup || m.store.changedKeys.count || m.store.level != 1;
    flow.setup = [[HisnSetup alloc] initWithPolicy:flow.before version:m.version];
    if (m.state <= HisnStateKilled) flow.before = m.policy; // nothing runs, so nothing is closed
    flow.version = m.version;
    flow.possible = HLibAll & ~(HLibFunctions & ~m.installed);
    flow.queue = dispatch_queue_create("com.yousef.hisn.setup", dispatch_queue_attr_make_with_qos_class(DISPATCH_QUEUE_SERIAL, QOS_CLASS_USER_INITIATED, 0));
    flow.saved = saved;
    HisnSetupWelcome *first = [HisnSetupWelcome new];
    first.flow = flow;
    HisnSetupNavigation *nav = [[HisnSetupNavigation alloc] initWithRootViewController:first];
    nav.presentationController.delegate = nav;
    [from presentViewController:nav animated:YES completion:nil];
}
