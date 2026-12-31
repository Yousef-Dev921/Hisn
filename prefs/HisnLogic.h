// Pure logic: Foundation only, no UIKit, so it can be tested on macOS.
#import <Foundation/Foundation.h>
#import "../tool/HCore.h"

// One switch on the Advanced page. A new one needs a row in HisnSwitches and the strings KEY and KEY_SUB in every
// language ("web.webgl": WEB_WEBGL). Its value at each level comes from HCore. The fixes come from shared/hisn_fixes.h.
typedef struct {
    __unsafe_unretained NSString *key;         // of the policy
    __unsafe_unretained NSString *group;       // string key of the group title; in ADV_ALLOWED "on" means allowed
    __unsafe_unretained NSString *failure;     // name of this part in the results of `verify`, or nil
    __unsafe_unretained NSString *mitigations; // ids in the database, separated by spaces, or nil
} HisnSwitch;
extern const HisnSwitch HisnSwitches[];
extern const NSUInteger HisnSwitchCount;

NSArray<NSString *> *HisnChoiceKeys(void);             // every policy key a user can change on the Advanced page
NSArray<NSString *> *HisnFixKeys(void);                // the settings of HisnFix.dylib, from shared/hisn_fixes.h
BOOL HisnFixNeeded(NSString *policyKey, NSString *version); // NO: this iOS version has Apple's own fix
BOOL HisnSwitchHere(NSString *policyKey, NSString *version); // NO: this iOS version has no such switch, or does it by itself
NSString *HisnIconFor(NSString *policyKey);            // a name of HisnIcons.m
NSString *HisnTitleKey(NSString *policyKey);           // "web.webgl" -> "WEB_WEBGL"
NSString *HisnSubKey(NSString *policyKey, NSString *version); // the line below the title: "WEB_WEBGL_SUB"
NSString *HisnTitleKeyForFailure(NSString *failure);   // nil when unknown

// What a protection does on an iOS version, as far as the version alone can tell. `name` is a mitigation id of the
// database, or "web.mathml", which has none. docs/VERSIONS.md "Protections by version" says the same (host_test.m).
typedef NS_ENUM(NSInteger, HisnHere) {
    HisnHereYes,
    HisnHereNotNeeded,   // the vulnerable code is not there, or Apple fixed it
    HisnHereByIOS,       // iOS does it by itself
    HisnHerePartly,
    HisnHereUnavailable,
};
HisnHere HisnProtectionHere(NSString *name, NSString *version, BOOL airDropCanAsk);
BOOL HisnWeakerThanLevel1(NSDictionary *policy); // YES: a report cannot confirm a version with these settings
// The protections that differ on this version: {string key of the name, string key of the value, key of a note or ""}.
NSArray<NSArray<NSString *> *> *HisnExceptions(NSString *version, BOOL airDropCanAsk);

// Checked reads from files that may be damaged or newer than this version: nil when the type is wrong.
NSDictionary *HisnDict(id v);
NSArray *HisnArray(id v);                              // empty, never nil
NSString *HisnText(id v);                              // nil when empty
NSInteger HisnInt(id v);                               // 0 when it is no number

// Only the statuses up to Reduced are counted as protection. General: a part or a compiler is off, but nothing shows that this affects the CVE.
typedef NS_ENUM(NSInteger, HisnStatus) { HisnStatusBlocked, HisnStatusRepaired, HisnStatusReduced, HisnStatusGeneral, HisnStatusDetect, HisnStatusNone, HisnStatusCount };

@interface HisnEntry : NSObject
@property (nonatomic, copy) NSString *cveID, *component, *impact, *area, *fixedIn;
@property (nonatomic, copy) NSString *part, *bug, *via;    // keys of CVE.strings: what is affected, what goes wrong, how it is reached
@property (nonatomic, copy) NSArray<NSString *> *campaigns;
@property (nonatomic, copy) NSArray<NSString *> *causes;   // policy keys of the settings behind `status`
@property (nonatomic) BOOL exploited, presumed;            // presumed: only a newer major version has a fix
@property (nonatomic) HisnStatus status;                   // on this device now
@property (nonatomic, readonly) NSInteger year;            // in which it got its number
- (HisnStatus)statusAtLevel:(NSInteger)level;              // with the plain values of the level
- (BOOL)isAddedByLevel:(NSInteger)level;                   // closed or made harder there, and better than one level below
@end

// The CVE page: whether the sentence of CVE.strings below a fact ("part", "bug" or "imp") says more than the fact itself,
BOOL HisnExplains(HisnEntry *e, NSString *kind);
// and whether the type of bug needs a row of its own: not where the impact row says the same.
BOOL HisnShowsBug(HisnEntry *e);

// CVEs by year, the newest first. The few from before HISN_FIRST_YEAR come last, as year 0.
enum { HISN_FIRST_YEAR = 2021 };
@interface HisnYear : NSObject
@property (nonatomic) NSInteger year;
@property (nonatomic, copy) NSArray<HisnEntry *> *entries;
@end
NSArray<HisnYear *> *HisnYears(NSArray<HisnEntry *> *entries);
NSString *HisnYearRange(NSArray<HisnYear *> *years);       // "2021–2026", without the older ones; nil when empty

// The text to show for a line of a level ("LV1_GAIN_1"), or nil where the line does not hold on this iOS version.
NSString *HisnLevelLine(NSString *key, NSString *version);

@interface HisnReport : NSObject
@property (nonatomic, copy) NSArray<HisnEntry *> *entries; // not fixed in this version; exploited first, then newest first
@property (nonatomic) NSUInteger total;                    // entries in the whole database
@property (nonatomic, copy) NSString *generated;           // "2026-12-24", or nil
@property (nonatomic, copy) NSString *years;               // of the whole database, "2021–2026"
@property (nonatomic) BOOL tooOld;                         // this iOS version is newer than the database: no entries
// nil if `root` does not have the expected form. `policy` is the one in use, `installed` what works on this device.
+ (instancetype)reportWithDatabase:(id)root version:(NSString *)version policy:(NSDictionary *)policy installed:(HLib)installed;
@end
