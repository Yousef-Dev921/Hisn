#import <UIKit/UIKit.h>
#import <Preferences/PSViewController.h>
#import "HisnMonitor.h"

// Address of the project. While this is empty, the rows that lead there stay hidden.
#define HISN_SOURCE_URL @"https://github.com/Yousef-Dev921/Hisn"
#define HISN_DEVELOPER "yousef_dev921" // on x.com

NSString *HisnL(NSString *key);                    // a missing key falls back to English, then to `key`
NSString *HisnWord(NSString *kind, NSString *text); // word from the database ("imp", "area", "bug", "via"), or `text` as it is
NSString *HisnExplain(NSString *kind, NSString *key); // one sentence of CVE.strings ("part", "bug", "imp"), or nil
NSString *HisnPartName(HisnEntry *e);              // "WebAssembly" where the database is more exact than Apple's "WebKit"
NSString *HisnNumber(NSInteger n);
NSString *HisnLatin(NSString *s);                  // stays left-to-right inside right-to-left text
NSString *HisnIOS(NSString *version);              // "iOS 16.5" as one unit
NSString *HisnDay(NSString *isoDate);              // "2026-12-24" in the format of the region
NSString *HisnTime(NSDate *date);
NSString *HisnList(NSArray<NSString *> *items);    // "a, b and c" in the language of the device
NSString *HisnShortList(NSArray<NSString *> *items); // "a, b, c, +5"
NSString *HisnLevelName(NSInteger level);
NSString *HisnStateTitleKey(HisnState state);      // the title of the main page in this state
NSString *HisnSupportTitle(HSupport *s);           // whether this iOS version is confirmed, as a title
NSString *HisnSupportBody(HSupport *s);            // the sentence under it, or nil
PSViewController *HisnVersionsPage(void);          // "Supported iOS Versions"
void HisnOpenIssue(NSString *form, NSDictionary<NSString *, NSString *> *fields); // a new report on GitHub, filled in; `form` is a file of .github/ISSUE_TEMPLATE
NSString *HisnStatusName(HisnStatus status);
NSString *HisnStatusText(HisnStatus status);        // what it means, one sentence
NSString *HisnStatusSymbol(HisnStatus status);
UIColor *HisnStatusColor(HisnStatus status);
NSString *HisnAppName(NSString *name);
NSString *HisnOldAppName(HisnOldApp *app);

@interface HisnRow : NSObject
+ (instancetype)title:(NSString *)title sub:(NSString *)sub value:(NSString *)value;
@property (nonatomic, copy) NSString *caption, *title, *sub, *note, *value; // caption: small, above the title; note: in the tint color under `sub`
@property (nonatomic, copy) NSString *symbol;      // of HisnIcons.m, or an SF Symbol; the words must say the same, it is only decoration
@property (nonatomic, strong) UIColor *color;      // of the symbol
@property (nonatomic) BOOL tile;                   // the symbol is white on a square of `color`, as in Settings itself; with `big`: as on the Home Screen
@property (nonatomic, copy) NSString *bullet;      // SF Symbol in `color` before every line of the title
@property (nonatomic, copy) NSArray<NSNumber *> *bar; // a number for each HisnStatus, drawn as one line; `sub` must say them too
@property (nonatomic, copy) NSString *spoken;      // for VoiceOver, when only the symbol says it
@property (nonatomic) BOOL big, bold, code, checked, spinning, opens, on;
@property (nonatomic) BOOL action;                 // the title looks like a button
@property (nonatomic) BOOL radio;                  // one of several choices: a circle in front, filled when `checked`
@property (nonatomic, copy) void (^info)(void);    // adds the button with the "i"
@property (nonatomic, copy) void (^tap)(void);
@property (nonatomic, copy) void (^toggle)(BOOL on); // makes it a switch
@end

@interface HisnSection : NSObject
+ (instancetype)header:(NSString *)header footer:(NSString *)footer rows:(NSArray<HisnRow *> *)rows;
@property (nonatomic, copy) NSString *header, *footer;
@property (nonatomic, copy) NSArray<HisnRow *> *rows;
@end

// A page made of rows. Subclasses return the rows for the present state in -sections; the page asks again when the
// monitor reports a change and after -update.
@interface HisnPage : PSViewController <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, readonly) UITableView *table;
- (NSArray<HisnSection *> *)sections;
- (void)update;
- (void)appeared;                                  // also when the Settings app comes back to the front
- (void)open:(PSViewController *)page;
- (void)alert:(NSString *)title body:(NSString *)body action:(NSString *)action handler:(void (^)(void))handler; // action nil: only OK
- (HisnRow *)restartRow;                           // "Close These Apps"; nil while there is nothing to restart
- (void)saved:(BOOL)ok;                            // after every write to the settings
// Reads the database in the background, then calls `use` on the main thread; nil when it could not be read.
- (void)loadReport:(void (^)(HisnReport *report))use;
@end

// "Blocked: 34, Mitigated: 20"
NSString *HisnCounts(const NSInteger count[HisnStatusCount]); // how many are blocked, patched and mitigated
NSArray<NSNumber *> *HisnBarOf(const NSInteger count[HisnStatusCount]); // for `bar` of a row

// The questions of HisnSetup.h, one page for each, and a page with the result. Nothing is saved before the last button.
void HisnPresentSetup(HisnPage *from, void (^saved)(BOOL ok));

@interface HisnRootController : HisnPage
@end
@interface HisnLevelController : HisnPage
@end
@interface HisnLevelDetailController : HisnPage
- (instancetype)initWithLevel:(NSInteger)level;
@end
@interface HisnAdvancedController : HisnPage
@end
@interface HisnAppsController : HisnPage
@end
@interface HisnSafetyController : HisnPage
@end
@interface HisnReportController : HisnPage
- (instancetype)initWithAddedLevel:(NSInteger)level; // only what this level adds over the one below; 0: everything
- (instancetype)initWithEntries:(NSArray<HisnEntry *> *)entries title:(NSString *)title; // these, with their own `status`
@property (nonatomic) BOOL planned;
@end
@interface HisnYearsController : HisnPage
- (instancetype)initWithEntries:(NSArray<HisnEntry *> *)entries;
@end
@interface HisnFixedController : HisnPage // rows that do not change, one level below a page that would get too long with them
- (instancetype)initWithTitle:(NSString *)title sections:(NSArray<HisnSection *> *)sections;
@end
@interface HisnEntryController : HisnPage
- (instancetype)initWithEntry:(HisnEntry *)entry;
@property (nonatomic) BOOL planned; // of an answer that is not in use yet: no status of this device
@end
@interface HisnCompatController : HisnPage
@end
@interface HisnSupportController : HisnPage
@end
@interface HisnAboutController : HisnPage
@end
