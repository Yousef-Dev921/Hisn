#import "HisnUI.h"
#import "HisnIcons.h"

static NSBundle *bundle(void) { return [NSBundle bundleForClass:HisnPage.class]; }

static NSString *lookup(NSString *key, NSString *table) {
    NSString *none = @"\x01", *s = [bundle() localizedStringForKey:key value:none table:table];
    if (![s isEqual:none]) return s;
    NSString *en = [bundle() pathForResource:@"en" ofType:@"lproj"];
    s = en ? [[NSBundle bundleWithPath:en] localizedStringForKey:key value:none table:table] : none;
    return [s isEqual:none] ? nil : s;
}

NSString *HisnL(NSString *key) { return lookup(key, nil) ?: key; }
static NSString *word(NSString *kind, NSString *key) { return key.length ? lookup([NSString stringWithFormat:@"%@.%@", kind, key], @"CVE") : nil; }
NSString *HisnWord(NSString *kind, NSString *text) { return word(kind, text) ?: HisnLatin(text); }
NSString *HisnExplain(NSString *kind, NSString *key) { return key.length ? word(kind, [key stringByAppendingString:@".text"]) : nil; }
NSString *HisnPartName(HisnEntry *e) {
    BOOL broad = [@[@"WebKit", @"WebKit Process Model", @"WebKit Sandboxing", @"Safari", @"JavaScriptCore", @"WebRTC", @"libxml2"] containsObject:e.component]; // Apple's other names are exact enough
    return (broad ? word(@"part", e.part) : nil) ?: HisnLatin(e.component);
}

// The device's own formats, unless Hisn has no translation for its language: a list or a date in another language than the
// text around it is hard to read.
static NSLocale *locale(void) {
    NSString *mine = bundle().preferredLocalizations.firstObject ?: @"en";
    NSString *(^language)(NSString *) = ^(NSString *l) { return [NSLocale componentsFromLocaleIdentifier:l][NSLocaleLanguageCode]; };
    NSLocale *phone = NSLocale.currentLocale;
    return [language(phone.localeIdentifier) isEqual:language(mine)] ? phone : [NSLocale localeWithLocaleIdentifier:mine];
}

NSString *HisnNumber(NSInteger n) {
    NSNumberFormatter *f = [NSNumberFormatter new];
    f.locale = locale();
    f.numberStyle = NSNumberFormatterDecimalStyle;
    return [f stringFromNumber:@(n)];
}

NSString *HisnLatin(NSString *s) {
    // Direction marks inside a name could turn the text around it.
    NSCharacterSet *marks = [NSCharacterSet characterSetWithCharactersInString:@"\u202A\u202B\u202C\u202D\u202E\u2066\u2067\u2068\u2069"];
    return [NSString stringWithFormat:@"\u2066%@\u2069", [[s componentsSeparatedByCharactersInSet:marks] componentsJoinedByString:@""]];
}

// Many Arabic lines begin with a Latin name ("WebGL: ..."), which would turn the whole line around. A mark before every
// paragraph sets the direction of the language that the strings are written in, whatever the first word is.
static NSString *directed(NSString *s) {
    static NSString *mark;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        BOOL rtl = [NSLocale characterDirectionForLanguage:bundle().preferredLocalizations.firstObject ?: @"en"] == NSLocaleLanguageDirectionRightToLeft;
        mark = rtl ? @"\u200F" : @"\u200E";
    });
    return s.length ? [mark stringByAppendingString:[s stringByReplacingOccurrencesOfString:@"\n" withString:[@"\n" stringByAppendingString:mark]]] : nil;
}

NSString *HisnIOS(NSString *version) { return HisnLatin([@"iOS " stringByAppendingString:version]); }

NSString *HisnDay(NSString *isoDate) {
    NSISO8601DateFormatter *f = [NSISO8601DateFormatter new];
    f.formatOptions = NSISO8601DateFormatWithFullDate;
    NSDate *d = isoDate ? [f dateFromString:isoDate] : nil;
    if (!d) return isoDate ? HisnLatin(isoDate) : @"-";
    NSDateFormatter *out = [NSDateFormatter new];
    out.locale = locale();
    out.dateStyle = NSDateFormatterLongStyle;
    out.timeZone = f.timeZone;
    return [out stringFromDate:d];
}

NSString *HisnTime(NSDate *date) {
    NSDateFormatter *f = [NSDateFormatter new];
    f.locale = locale();
    f.dateStyle = NSDateFormatterMediumStyle;
    f.timeStyle = NSDateFormatterShortStyle;
    f.doesRelativeDateFormatting = YES;
    return [f stringFromDate:date];
}

NSString *HisnList(NSArray<NSString *> *items) {
    NSListFormatter *f = [NSListFormatter new];
    f.locale = locale();
    return [f stringFromItems:items] ?: [items componentsJoinedByString:@", "];
}
NSString *HisnShortList(NSArray<NSString *> *items) {
    if (items.count <= 4) return HisnList(items);
    // Each name is isolated, so that one in another script cannot reorder the line.
    NSMutableArray *shown = [NSMutableArray array];
    for (NSString *item in [items subarrayWithRange:NSMakeRange(0, 3)]) [shown addObject:[NSString stringWithFormat:@"\u2068%@\u2069", item]];
    [shown addObject:HisnLatin([@"+" stringByAppendingString:HisnNumber((NSInteger)items.count - 3)])];
    return [shown componentsJoinedByString:HisnL(@"COUNT_SEPARATOR")];
}
void HisnOpenIssue(NSString *form, NSDictionary<NSString *, NSString *> *fields) {
    NSURLComponents *c = [NSURLComponents componentsWithString:HISN_SOURCE_URL @"/issues/new"];
    NSMutableArray *items = [NSMutableArray arrayWithObject:[NSURLQueryItem queryItemWithName:@"template" value:[form stringByAppendingString:@".yml"]]];
    for (NSString *k in fields) [items addObject:[NSURLQueryItem queryItemWithName:k value:fields[k]]];
    c.queryItems = items;
    c.percentEncodedQuery = [c.percentEncodedQuery stringByReplacingOccurrencesOfString:@"+" withString:@"%2B"];
    if (c.URL) [UIApplication.sharedApplication openURL:c.URL options:@{} completionHandler:nil];
}

NSString *HisnLevelName(NSInteger level) { return HisnL([NSString stringWithFormat:@"LEVEL_%ld", (long)level]); }

static NSString *statusKey(HisnStatus s) { return @[@"ST_BLOCKED", @"ST_REPAIRED", @"ST_REDUCED", @"ST_GENERAL", @"ST_DETECT", @"ST_NONE"][(NSUInteger)s]; }
NSString *HisnStatusName(HisnStatus s) { return HisnL(statusKey(s)); }
NSString *HisnStatusText(HisnStatus s) { return HisnL([statusKey(s) stringByAppendingString:@"_TEXT"]); }
NSString *HisnStatusSymbol(HisnStatus s) { return @[@"checkmark.circle.fill", @"wrench.fill", @"circle.lefthalf.filled", @"circle.dashed", @"eye.fill", @"circle"][(NSUInteger)s]; }
UIColor *HisnStatusColor(HisnStatus s) { return s <= HisnStatusReduced ? UIColor.systemGreenColor : UIColor.secondaryLabelColor; }

NSString *HisnAppName(NSString *name) {
    if ([name isEqual:@"web"]) return HisnL(@"OA_WEB");
    // Brand names stay as they are; Apple's apps have a translated name.
    return lookup([@"OA_" stringByAppendingString:name], nil) ?: @{@"Telegraph": @"Telegram", @"signal": @"Signal"}[name] ?: HisnLatin(name);
}

@interface LSApplicationProxy : NSObject // MobileCoreServices
+ (id)applicationProxyForIdentifier:(NSString *)identifier;
- (NSString *)localizedName;
@end

NSString *HisnOldAppName(HisnOldApp *a) {
    if (!a.bundle.length) return HisnAppName([a.title hasPrefix:@"com.apple.WebKit."] ? @"web" : a.title);
    NSString *own = lookup([@"OA_" stringByAppendingString:[a.bundle componentsSeparatedByString:@"."].lastObject], nil);
    if (own) return own;
    Class c = NSClassFromString(@"LSApplicationProxy"); // the name as the Home Screen shows it
    id proxy = [c respondsToSelector:@selector(applicationProxyForIdentifier:)] ? [c applicationProxyForIdentifier:a.bundle] : nil;
    id name = [proxy respondsToSelector:@selector(localizedName)] ? [proxy localizedName] : nil;
    return [name isKindOfClass:NSString.class] && [name length] ? name : HisnLatin(a.title);
}

NSString *HisnCounts(const NSInteger count[HisnStatusCount]) {
    NSString *separator = HisnL(@"COUNT_SEPARATOR");
    BOOL spaces = [separator hasSuffix:@" "]; // Chinese and Japanese lines may break inside a word
    NSMutableArray *parts = [NSMutableArray array];
    for (HisnStatus s = HisnStatusBlocked; s <= HisnStatusReduced; s++) {
        if (!count[s] && (s != HisnStatusReduced || parts.count)) continue; // no "0" beside a number
        NSString *part = [NSString stringWithFormat:HisnL(@"COUNT_ITEM"), HisnStatusName(count[s] ? s : HisnStatusBlocked), HisnNumber(count[s])];
        part = [part stringByReplacingOccurrencesOfString:@" " withString:@"\u00a0"]; // a line only breaks between two counts
        if (!spaces) part = [part stringByReplacingOccurrencesOfString:@"(?<=.)(?=.)" withString:@"\u2060" options:NSRegularExpressionSearch range:NSMakeRange(0, part.length)];
        [parts addObject:part];
    }
    return [parts componentsJoinedByString:separator];
}

NSArray<NSNumber *> *HisnBarOf(const NSInteger count[HisnStatusCount]) {
    NSMutableArray *parts = [NSMutableArray array];
    for (int s = 0; s < HisnStatusCount; s++) [parts addObject:@(count[s])];
    return parts;
}

@implementation HisnRow
+ (instancetype)title:(NSString *)title sub:(NSString *)sub value:(NSString *)value {
    HisnRow *r = [self new];
    r.title = title; r.sub = sub; r.value = value;
    return r;
}
@end

@implementation HisnSection
+ (instancetype)header:(NSString *)header footer:(NSString *)footer rows:(NSArray<HisnRow *> *)rows {
    HisnSection *s = [self new];
    s.header = header; s.footer = footer; s.rows = rows;
    return s;
}
@end

// One line divided by status. The shades differ in brightness too, not only in color.
@interface HisnBar : UIView
@property (nonatomic, copy) NSArray<NSNumber *> *parts;
@end

@implementation HisnBar
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) { self.opaque = NO; self.contentMode = UIViewContentModeRedraw; }
    return self;
}
- (CGSize)intrinsicContentSize { return CGSizeMake(UIViewNoIntrinsicMetric, 8); }
- (void)setParts:(NSArray<NSNumber *> *)parts { _parts = [parts copy]; [self setNeedsDisplay]; }
- (void)drawRect:(CGRect)__unused dirty {
    NSArray *colors = @[UIColor.systemGreenColor, [UIColor.systemGreenColor colorWithAlphaComponent:0.7], [UIColor.systemGreenColor colorWithAlphaComponent:0.4], UIColor.systemGray3Color, UIColor.systemGray2Color, UIColor.systemFillColor];
    CGFloat width = self.bounds.size.width, height = self.bounds.size.height, gap = 2, x = 0;
    double total = 0;
    NSUInteger used = 0;
    for (NSNumber *n in _parts) { total += n.doubleValue; used += n.integerValue > 0; }
    if (!total) return;
    [[UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:height / 2] addClip];
    CGFloat room = width - gap * (CGFloat)(used - 1);
    BOOL rtl = self.effectiveUserInterfaceLayoutDirection == UIUserInterfaceLayoutDirectionRightToLeft;
    for (NSUInteger i = 0; i < _parts.count && i < colors.count; i++) {
        if (_parts[i].integerValue <= 0) continue;
        CGFloat w = room * _parts[i].doubleValue / total;
        [colors[i] setFill];
        UIRectFillUsingBlendMode(CGRectMake(rtl ? width - x - w : x, 0, w, height), kCGBlendModeNormal);
        x += w + gap;
    }
}
@end

// Symbol, texts and value. The value goes below the texts when both do not fit on one line.
@interface HisnCell : UITableViewCell
@property (nonatomic, strong) HisnRow *row;
@end

@implementation HisnCell {
    UIImageView *_symbol;
    UILabel *_caption, *_title, *_sub, *_note, *_value;
    UIStackView *_outer, *_body;
    UISwitch *_switch;
    HisnBar *_bar;
    NSLayoutConstraint *_symbolWidth, *_symbolHeight;
}

static UILabel *label(UIFontTextStyle style, UIColor *color) {
    UILabel *l = [UILabel new];
    l.font = [UIFont preferredFontForTextStyle:style];
    l.adjustsFontForContentSizeCategory = YES;
    l.textColor = color;
    l.numberOfLines = 0;
    return l;
}

// Only on a change: a stack view counts "hidden" repeated during an animation, and one "shown" then draws the view without room for it.
static void hide(UIView *v, BOOL hidden) { if (v.hidden != hidden) v.hidden = hidden; }

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)rid {
    if (!(self = [super initWithStyle:style reuseIdentifier:rid])) return nil;
    _caption = label(UIFontTextStyleFootnote, UIColor.secondaryLabelColor);
    _title = label(UIFontTextStyleBody, UIColor.labelColor);
    _sub = label(UIFontTextStyleSubheadline, UIColor.secondaryLabelColor);
    _note = label(UIFontTextStyleSubheadline, UIColor.systemBlueColor);
    _value = label(UIFontTextStyleBody, UIColor.secondaryLabelColor);
    [_value setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh + 1 forAxis:UILayoutConstraintAxisHorizontal];
    _symbol = [UIImageView new];
    _symbol.contentMode = UIViewContentModeCenter;
    _symbolWidth = [_symbol.widthAnchor constraintEqualToConstant:0];
    _symbolWidth.priority = UILayoutPriorityRequired - 1; // the stack view removes the width of a hidden symbol
    _symbolHeight = [_symbol.heightAnchor constraintEqualToConstant:0];
    _symbolHeight.priority = UILayoutPriorityRequired - 1;
    _symbol.layer.cornerCurve = kCACornerCurveContinuous;
    _bar = [HisnBar new];
    UIStackView *texts = [[UIStackView alloc] initWithArrangedSubviews:@[_caption, _title, _sub, _note]];
    texts.axis = UILayoutConstraintAxisVertical;
    texts.spacing = 3;
    _body = [[UIStackView alloc] initWithArrangedSubviews:@[texts, _value]];
    UIStackView *column = [[UIStackView alloc] initWithArrangedSubviews:@[_body, _bar]]; // bars of all rows have the same length
    column.axis = UILayoutConstraintAxisVertical;
    column.spacing = 8;
    _outer = [[UIStackView alloc] initWithArrangedSubviews:@[_symbol, column]];
    _outer.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_outer];
    UILayoutGuide *m = self.contentView.layoutMarginsGuide;
    NSLayoutConstraint *bottom = [_outer.bottomAnchor constraintEqualToAnchor:m.bottomAnchor];
    bottom.priority = UILayoutPriorityRequired - 1; // the table's first, estimated height may be smaller
    [NSLayoutConstraint activateConstraints:@[[_outer.topAnchor constraintEqualToAnchor:m.topAnchor], bottom, [_outer.leadingAnchor constraintEqualToAnchor:m.leadingAnchor],
        [_outer.trailingAnchor constraintEqualToAnchor:m.trailingAnchor], [self.contentView.heightAnchor constraintGreaterThanOrEqualToConstant:44], _symbolWidth]];
    _switch = [UISwitch new];
    [_switch addTarget:self action:@selector(switched) forControlEvents:UIControlEventValueChanged];
    self.isAccessibilityElement = YES;
    return self;
}

- (void)switched { if (self.row.toggle) self.row.toggle(_switch.on); }

// Every line gets a symbol, and its further lines start below its text.
static NSAttributedString *bulleted(HisnRow *r, UIFont *font) {
    CGFloat indent = [UIFontMetrics.defaultMetrics scaledValueForValue:26];
    NSMutableParagraphStyle *p = [NSMutableParagraphStyle new];
    p.paragraphSpacing = 8;
    p.headIndent = indent;
    p.tabStops = @[[[NSTextTab alloc] initWithTextAlignment:NSTextAlignmentNatural location:indent options:@{}]];
    UIImage *image = [[UIImage systemImageNamed:r.bullet withConfiguration:[UIImageSymbolConfiguration configurationWithTextStyle:UIFontTextStyleSubheadline]] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    NSMutableAttributedString *all = [NSMutableAttributedString new];
    for (NSString *line in [directed(r.title) componentsSeparatedByString:@"\n"]) {
        if (all.length) [all appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n"]];
        NSMutableAttributedString *a = [[NSMutableAttributedString alloc] initWithString:[line substringToIndex:MIN(line.length, 1u)]]; // the direction mark comes first
        NSMutableAttributedString *symbol = [[NSAttributedString attributedStringWithAttachment:[NSTextAttachment textAttachmentWithImage:image]] mutableCopy];
        [symbol addAttribute:NSForegroundColorAttributeName value:r.color ?: UIColor.secondaryLabelColor range:NSMakeRange(0, symbol.length)];
        [a appendAttributedString:symbol];
        [a appendAttributedString:[[NSAttributedString alloc] initWithString:[@"\t" stringByAppendingString:[line substringFromIndex:MIN(line.length, 1u)]] attributes:@{NSForegroundColorAttributeName: UIColor.labelColor}]];
        [all appendAttributedString:a];
    }
    [all addAttributes:@{NSFontAttributeName: font, NSParagraphStyleAttributeName: p} range:NSMakeRange(0, all.length)];
    return all;
}

static UIImage *picture(NSString *name, CGFloat side, UIImageSymbolConfiguration *size) {
    if (!name) return nil;
    if (!HisnHasIcon(name)) return [UIImage systemImageNamed:name withConfiguration:size];
    static NSCache *cache;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cache = [NSCache new]; });
    NSString *key = [NSString stringWithFormat:@"%@ %.1f", name, side];
    UIImage *image = [cache objectForKey:key];
    if (!image) {
        image = [[[[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(side, side)] imageWithActions:^(UIGraphicsImageRendererContext *c) { HisnDrawIcon(c.CGContext, name, side); }]
            imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        [cache setObject:image forKey:key];
    }
    return image;
}

- (void)setRow:(HisnRow *)r {
    _row = r;
    _caption.text = directed(r.caption); _sub.text = directed(r.sub); _note.text = directed(r.note); _value.text = directed(r.value);
    UIFont *font = [UIFont preferredFontForTextStyle:r.big ? UIFontTextStyleTitle3 : r.bold ? UIFontTextStyleHeadline : UIFontTextStyleBody];
    if (r.big) font = [UIFont fontWithDescriptor:[font.fontDescriptor fontDescriptorWithSymbolicTraits:UIFontDescriptorTraitBold] ?: font.fontDescriptor size:0];
    if (r.code) font = [[UIFontMetrics metricsForTextStyle:UIFontTextStyleBody] scaledFontForFont:[UIFont monospacedSystemFontOfSize:15 weight:UIFontWeightRegular]];
    NSMutableParagraphStyle *lines = [NSMutableParagraphStyle new];
    lines.paragraphSpacing = 6;
    if (r.code) lines.baseWritingDirection = NSWritingDirectionLeftToRight; // English text or a command
    if (r.code && !r.tap) lines.alignment = NSTextAlignmentLeft;
    if (r.big) lines.alignment = NSTextAlignmentCenter;
    _sub.textAlignment = r.big ? NSTextAlignmentCenter : NSTextAlignmentNatural;
    _title.attributedText = r.bullet ? bulleted(r, font) : [[NSAttributedString alloc] initWithString:(r.code ? r.title : directed(r.title)) ?: @"" attributes:@{NSFontAttributeName: font, NSParagraphStyleAttributeName: lines,
                                                                      NSForegroundColorAttributeName: r.action && !r.spinning ? UIColor.systemBlueColor : UIColor.labelColor}];
    _value.textColor = r.code && r.tap ? UIColor.systemBlueColor : UIColor.secondaryLabelColor;
    _sub.textColor = r.big ? UIColor.labelColor : UIColor.secondaryLabelColor;
    for (UILabel *l in @[_caption, _title, _sub, _note, _value]) hide(l, !l.text.length);
    hide(_bar, !r.bar);
    _bar.parts = r.bar;
    // Three looks: the status in the middle of its row, a square as in Settings, or a plain symbol beside the first line.
    NSString *symbol = r.radio ? r.checked ? @"checkmark.circle.fill" : @"circle" : r.symbol;
    BOOL shape = r.big || r.tile;
    CGFloat side = [UIFontMetrics.defaultMetrics scaledValueForValue:r.big ? 64 : r.tile ? 29 : 24];
    UIColor *color = r.radio ? r.checked ? UIColor.systemBlueColor : UIColor.systemGray2Color : r.color ?: UIColor.secondaryLabelColor;
    UIImageSymbolConfiguration *size = shape ? [UIImageSymbolConfiguration configurationWithPointSize:side * (r.big ? 0.5 : 0.55) weight:UIImageSymbolWeightMedium] : [UIImageSymbolConfiguration configurationWithTextStyle:UIFontTextStyleBody];
    hide(_symbol, !symbol);
    _symbol.image = picture(symbol, side * (r.big ? 0.62 : r.tile ? 0.72 : 0.92), size);
    _symbolWidth.constant = _symbolHeight.constant = side;
    _symbolHeight.active = shape;
    _symbol.tintColor = r.tile ? UIColor.whiteColor : color;
    _symbol.backgroundColor = r.tile ? color : r.big ? [color colorWithAlphaComponent:0.15] : nil;
    _symbol.layer.cornerRadius = r.tile ? side * 0.23 : r.big ? side / 2 : 0;
    _outer.axis = r.big ? UILayoutConstraintAxisVertical : UILayoutConstraintAxisHorizontal;
    _outer.alignment = shape ? UIStackViewAlignmentCenter : UIStackViewAlignmentTop;
    _outer.spacing = 12;
    self.contentView.directionalLayoutMargins = r.big ? NSDirectionalEdgeInsetsMake(20, 20, 18, 20) : NSDirectionalEdgeInsetsMake(11, 20, 11, 8);
    // Lines between rows start below the text.
    self.separatorInset = UIEdgeInsetsMake(0, 20 + (symbol && !r.big ? side + _outer.spacing : 0), 0, 0);

    self.accessoryType = r.info ? UITableViewCellAccessoryDetailButton : r.checked && !r.radio ? UITableViewCellAccessoryCheckmark : r.opens ? UITableViewCellAccessoryDisclosureIndicator : UITableViewCellAccessoryNone;
    self.accessoryView = nil;
    if (r.toggle) {
        if (_switch.on != r.on) _switch.on = r.on;
        self.accessoryView = _switch;
    } else if (r.spinning) {
        UIActivityIndicatorView *spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
        [spinner startAnimating];
        self.accessoryView = spinner;
    }
    self.selectionStyle = r.tap ? UITableViewCellSelectionStyleDefault : UITableViewCellSelectionStyleNone;

    // One element per row for VoiceOver.
    self.accessibilityCustomActions = r.info ? @[[[UIAccessibilityCustomAction alloc] initWithName:HisnL(@"DETAILS") actionHandler:^BOOL(UIAccessibilityCustomAction *__unused a) { r.info(); return YES; }]] : nil;
    NSMutableArray *spoken = [NSMutableArray array];
    for (NSString *t in @[r.caption ?: @"", r.title ?: @"", r.sub ?: @"", r.note ?: @""]) if (t.length) [spoken addObject:t];
    self.accessibilityLabel = [spoken componentsJoinedByString:@". "];
    self.accessibilityValue = r.toggle ? _switch.accessibilityValue : r.value ?: r.spoken;
    self.accessibilityTraits = r.toggle ? _switch.accessibilityTraits : (r.tap ? UIAccessibilityTraitButton : UIAccessibilityTraitStaticText) | (r.checked ? UIAccessibilityTraitSelected : 0) | (r.big ? UIAccessibilityTraitHeader : 0);
}

- (BOOL)accessibilityActivate {
    if (!self.row.toggle) return [super accessibilityActivate];
    [_switch setOn:!_switch.on animated:YES];
    [self switched];
    return YES;
}

// The table asks for the height here, so this is where the direction is chosen and every label learns its width.
- (CGSize)systemLayoutSizeFittingSize:(CGSize)size withHorizontalFittingPriority:(UILayoutPriority)h verticalFittingPriority:(UILayoutPriority)v {
    if (self.bounds.size.width != size.width) self.bounds = CGRectMake(0, 0, size.width, self.bounds.size.height);
    [self setNeedsLayout];
    [self layoutIfNeeded]; // gives the content view its width beside the switch or the arrow
    CGFloat room = self.contentView.layoutMarginsGuide.layoutFrame.size.width - (!_symbol.hidden && !self.row.big ? _symbolWidth.constant + _outer.spacing : 0);
    CGSize any = CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX);
    CGFloat value = self.row.value.length ? ceil([_value sizeThatFits:any].width) : 0;
    CGFloat texts = [_title sizeThatFits:any].width, sub = value ? [_sub sizeThatFits:any].width : 0;
    if (sub > room / 2) { // may use more lines, but no word may be cut in two
        sub = room / 2;
        CFStringTokenizerRef t = CFStringTokenizerCreate(NULL, (__bridge CFStringRef)_sub.text, CFRangeMake(0, _sub.text.length), kCFStringTokenizerUnitLineBreak, NULL);
        while (t && CFStringTokenizerAdvanceToNextToken(t)) {
            CFRange r = CFStringTokenizerGetCurrentTokenRange(t);
            NSString *w = [[_sub.text substringWithRange:NSMakeRange(r.location, r.length)] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
            sub = MAX(sub, ceil([w sizeWithAttributes:@{NSFontAttributeName: _sub.font}].width));
        }
        if (t) CFRelease(t);
    }
    texts = MAX(texts, sub);
    BOOL below = value && (UIContentSizeCategoryIsAccessibilityCategory(self.traitCollection.preferredContentSizeCategory) || texts + 12 + value > room);
    _body.axis = below ? UILayoutConstraintAxisVertical : UILayoutConstraintAxisHorizontal;
    _body.spacing = below ? 3 : 12;
    [_value setContentHuggingPriority:below ? UILayoutPriorityDefaultLow : UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    _value.preferredMaxLayoutWidth = room;
    for (UILabel *l in @[_caption, _title, _sub, _note]) l.preferredMaxLayoutWidth = below || !value ? room : room - value - 12;
    return [super systemLayoutSizeFittingSize:size withHorizontalFittingPriority:h verticalFittingPriority:v];
}
@end

@implementation HisnFixedController {
    NSArray<HisnSection *> *_fixed;
}
- (instancetype)initWithTitle:(NSString *)title sections:(NSArray<HisnSection *> *)sections {
    if ((self = [super init])) { self.title = title; _fixed = [sections copy]; }
    return self;
}
- (NSArray<HisnSection *> *)sections { return _fixed; }
@end

@implementation HisnPage {
    NSArray<HisnSection *> *_shown;
    NSArray *_shape;
    NSUInteger _seen;
    NSTimer *_timer;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    _table = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStyleInsetGrouped];
    _table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _table.cellLayoutMarginsFollowReadableWidth = YES;
    _table.estimatedRowHeight = 60;
    _table.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [_table registerClass:HisnCell.class forCellReuseIdentifier:@"row"];
    _table.dataSource = self;
    _table.delegate = self;
    [self.view addSubview:_table];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(cameBack) name:UIApplicationDidBecomeActiveNotification object:nil];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self appeared];
    [HisnMonitor.shared refresh];
    [self update];
    __weak HisnPage *weakSelf = self;
    [_timer invalidate];
    _timer = [NSTimer scheduledTimerWithTimeInterval:0.5 repeats:YES block:^(NSTimer *t) {
        HisnPage *page = weakSelf;
        if (!page) { [t invalidate]; return; }
        [HisnMonitor.shared refresh];
        if (HisnMonitor.shared.changes != page->_seen) [page update];
    }];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [_timer invalidate];
    _timer = nil;
}

- (void)cameBack { if (_timer) [self appeared]; }
- (void)appeared {}
- (NSArray<HisnSection *> *)sections { return @[]; }

- (void)update {
    if (!self.isViewLoaded) return;
    _seen = HisnMonitor.shared.changes;
    _shown = [self sections];
    NSMutableArray *shape = [NSMutableArray array];
    for (HisnSection *s in _shown) [shape addObjectsFromArray:@[s.header ?: @"", s.footer ?: @"", @(s.rows.count)]];
    BOOL same = [shape isEqual:_shape];
    _shape = shape;
    // Keeping the cells keeps a moving switch, the scroll position and the VoiceOver focus.
    if (!same) { [_table reloadData]; return; }
    // Every row, not only the visible ones: the table keeps cells just off the screen and shows them again as they are.
    NSMutableArray *rows = [NSMutableArray array];
    for (NSUInteger s = 0; s < _shown.count; s++)
        for (NSUInteger r = 0; r < _shown[s].rows.count; r++) [rows addObject:[NSIndexPath indexPathForRow:(NSInteger)r inSection:(NSInteger)s]];
    [_table reconfigureRowsAtIndexPaths:rows];
}

- (HisnRow *)rowAt:(NSIndexPath *)ip { return _shown[(NSUInteger)ip.section].rows[(NSUInteger)ip.row]; }
- (NSInteger)numberOfSectionsInTableView:(UITableView *)__unused t { return (NSInteger)_shown.count; }
- (NSInteger)tableView:(UITableView *)__unused t numberOfRowsInSection:(NSInteger)s { return (NSInteger)_shown[(NSUInteger)s].rows.count; }
- (NSString *)tableView:(UITableView *)__unused t titleForHeaderInSection:(NSInteger)s { return directed(_shown[(NSUInteger)s].header); }
- (void)tableView:(UITableView *)__unused t willDisplayHeaderView:(UIView *)v forSection:(NSInteger)s { // before iOS 18 the table writes "IOS"
    if ([v isKindOfClass:UITableViewHeaderFooterView.class]) ((UITableViewHeaderFooterView *)v).textLabel.text = directed(_shown[(NSUInteger)s].header);
}
- (NSString *)tableView:(UITableView *)__unused t titleForFooterInSection:(NSInteger)s { return directed(_shown[(NSUInteger)s].footer); }

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip {
    HisnCell *cell = [t dequeueReusableCellWithIdentifier:@"row" forIndexPath:ip];
    cell.row = [self rowAt:ip];
    return cell;
}

- (BOOL)tableView:(UITableView *)__unused t shouldHighlightRowAtIndexPath:(NSIndexPath *)ip { return [self rowAt:ip].tap != nil; }

- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [t deselectRowAtIndexPath:ip animated:YES];
    HisnRow *r = [self rowAt:ip];
    if (r.tap) r.tap();
}

- (void)tableView:(UITableView *)__unused t accessoryButtonTappedForRowWithIndexPath:(NSIndexPath *)ip {
    HisnRow *r = [self rowAt:ip];
    if (r.info) r.info();
}

- (void)open:(PSViewController *)page {
    page.rootController = self.rootController;
    page.parentController = self;
    [self.navigationController pushViewController:page animated:YES];
}

- (void)alert:(NSString *)title body:(NSString *)body action:(NSString *)action handler:(void (^)(void))handler {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:directed(title) message:directed(body) preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:HisnL(action ? @"CANCEL" : @"OK") style:UIAlertActionStyleCancel handler:nil]];
    if (action) [a addAction:[UIAlertAction actionWithTitle:action style:UIAlertActionStyleDefault handler:^(UIAlertAction *__unused x) { handler(); }]];
    [self presentViewController:a animated:YES completion:nil];
}

- (HisnRow *)restartRow {
    HisnMonitor *m = HisnMonitor.shared;
    BOOL busy = [m isChecking:@"restart"];
    if (!busy && !m.verify.canRestart) return nil;
    HisnRow *r = [HisnRow title:HisnL(@"RESTART_APPS") sub:nil value:nil];
    r.action = YES;
    r.spinning = busy;
    __weak HisnPage *weakSelf = self;
    if (!busy) r.tap = ^{ [m check:@"restart"]; [weakSelf update]; };
    return r;
}

- (void)saved:(BOOL)ok {
    if (!ok) [self alert:HisnL(@"SAVE_FAILED") body:HisnL(@"SAVE_FAILED_BODY") action:nil handler:nil];
    [HisnMonitor.shared refresh];
    [self update];
}

- (void)loadReport:(void (^)(HisnReport *))use {
    HisnMonitor *m = HisnMonitor.shared;
    NSString *version = m.version;
    NSDictionary *policy = m.policy;
    HLib installed = m.installed;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        HisnReport *r;
        @autoreleasepool { r = [HisnReport reportWithDatabase:[m database] version:version policy:policy installed:installed]; }
        dispatch_async(dispatch_get_main_queue(), ^{ use(r); });
    });
}
@end
