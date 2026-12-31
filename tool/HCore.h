// Pure logic: no iOS-only API, also compiled by the macOS host test.
#import <Foundation/Foundation.h>
#include "../shared/hisn_policy.h"
#include "../shared/hisn_support.h"

#define HISN_VERSION "1.0.3"

// Dotted numeric versions; missing parts are 0 (16.5 == 16.5.0).
NSComparisonResult HVersionCompare(NSString *a, NSString *b);

// Absent: the vulnerable code does not exist in this version ("absent" of the database entry).
typedef NS_ENUM(NSInteger, HExposure) { HExposureFixed, HExposureOpen, HExposurePresumedOpen, HExposureUnknown, HExposureAbsent };
// Uses "absent" and "fix": {"16":"16.6"}. Rules are in db/README.md; no data at all => unknown.
HExposure HExposureOf(NSDictionary *cve, NSString *os);

NSArray<NSString *> *HPolicyKeys(void);                    // stable file order, without "version"
NSDictionary<NSString *, NSString *> *HLevelDefaults(NSInteger level);
NSString *HNormalizeValue(NSString *key, id raw);          // nil when not allowed
// prefs keys use "_" for "."; invalid values are ignored and explained in warnings.
NSDictionary<NSString *, NSString *> *HBuildPolicy(NSDictionary *prefs, NSInteger forcedLevel,
                                                   NSMutableArray<NSString *> *warnings);
NSString *HSerializePolicy(NSDictionary<NSString *, NSString *> *policy);
NSDictionary<NSString *, NSString *> *HParsePolicy(NSData *data); // nil when invalid

// What works on this device: Hisn's dylibs, the WebKit functions that turn a feature off, and settings of
// iOS: WebKit's lockdown preference, Siri and Today View on the lock screen, AirDrop.
typedef NS_OPTIONS(NSUInteger, HLib) {
    HLibWeb = 1, HLibMedia = 2, HLibFix = 4, HLibFiles = HLibWeb | HLibMedia | HLibFix,
    HLibWebGL = 8, HLibWebAudio = 16, HLibWebRTC = 32, HLibExtras = 64,
    HLibAnimation = 512, HLibHistory = 1024, HLibColor = 2048, HLibBackup = 4096, HLibRestore = 8192,
    HLibFunctions = HLibWebGL | HLibWebAudio | HLibWebRTC | HLibExtras | HLibAnimation | HLibHistory | HLibColor | HLibBackup | HLibRestore,
    HLibLockdown = 128, HLibLockScreen = 256, HLibAirDrop = 16384,
    HLibSettings = HLibLockdown | HLibLockScreen | HLibAirDrop, HLibAll = HLibFiles | HLibFunctions | HLibSettings
};
HLib HFunctionsIn(NSData *symbols, NSString *os);          // from the text of symbols.conf
// Every mitigation Hisn has: "active", or why it is not: setting, library, symbols (WebKit functions not found),
// preference (not set), ios (not on this version).
NSDictionary<NSString *, NSString *> *HMitigationStates(NSDictionary *policy, HLib installed, NSString *os);
// The active ones.
NSSet<NSString *> *HActiveMitigations(NSDictionary *policy, HLib installed, NSString *os);
BOOL HHasLockdown(NSString *os);                           // iOS 15 has no Lockdown Mode for web pages
BOOL HAirDropCanAsk(void);                                 // this iOS knows the switch "ask before every file"
// Status of one CVE under the real policy, not only its nominal level.
NSString *HEffectiveStatus(NSDictionary *cve, NSDictionary *policy, NSSet *active);
BOOL HPathInside(NSString *path, NSString *dir);
NSDictionary<NSString *, NSString *> *HStateParts(NSString *state); // "a=1;b=2"
// Protections of the policy that the state text says could not be installed: policy (the process could not read policy.conf),
// features, extras, shared (shared workers), fonts (web fonts), pdf, iokit, xslt, types, hooks, msg.
NSArray<NSString *> *HStateFailures(NSDictionary *policy, NSString *state, BOOL web);
// Compares the state text of HisnWeb (web) or HisnMedia with the policy. nil: matches; "outdated": the process
// still has older settings; "partial": HStateFailures names what is missing.
NSString *HStateProblem(NSDictionary *policy, NSString *state, NSString *os, BOOL web, BOOL on);
// The compatibility report: short lines that a user reads before sending them, and tests/compat/reports.py reads
// afterwards. No app names, no names of files, nothing that belongs to one device only. `facts`: hisn, os, build, model, cpu,
// jailbreak, state (on, off, disabled, safe-mode, stopped), policy, installed, missing (function names), unapplied (setting keys,
// or "policy"), fixes and rows (as in `verify`), services (a number).
// Beside them it says where a part failed, what was refused (counts, always a line, also "none"; not for msg.resend and
// lock.usb, which would tell of an attack), which patch its only program does not have, and (`bare`) which network service runs
// without HisnFix. A row with "mismatch" started after the last change and yet has other settings.
NSArray<NSString *> *HReportLines(NSDictionary *facts);
NSString *HProcessor(void);                                // "arm64" or "arm64e"

// The processor groups of shared/hisn_support.h.
typedef NS_ENUM(NSInteger, HChip) { HChipA11, HChipA13, HChipNewer };
HChip HChipOf(NSString *model, NSString *cpu);                            // ("iPhone14,7", "arm64e")
BOOL HSupportCovers(NSString *os, NSString *model, NSString *cpu);        // a model that cannot be read: only the version decides
NSArray<NSString *> *HSupportRanges(HChip chip);                          // "15.0–18.7.1"

// What is known about this package on one iOS version and processor type. The first state that applies counts.
typedef NS_ENUM(NSInteger, HSupportState) {
    HSupportOutside,     // the package does not cover this version on this processor
    HSupportBeta,        // no report can confirm a beta
    HSupportProblem,     // a problem with this version of Hisn was reported
    HSupportTested,      // confirmed, the developer's test
    HSupportReported,    // confirmed by reports
    HSupportOlder,       // confirmed with an older Hisn only
    HSupportUnconfirmed,
};
@interface HSupport : NSObject
@property (nonatomic) HSupportState state;
@property (nonatomic) NSInteger level;          // the highest level behind a confirmation, 0: none
@property (nonatomic) BOOL tested;             // HSupportProblem: the developer tested this version all the same
@property (nonatomic, copy) NSString *older;    // the Hisn version of HSupportOlder
@property (nonatomic) BOOL chipConfirmed;       // some iOS version is confirmed on this processor type
@property (nonatomic, readonly) BOOL confirmed; // this version of Hisn is confirmed here
@end
// `devices` is the content of db/devices.json, of any shape. `build` may be nil.
HSupport *HSupportOf(id devices, NSString *os, NSString *build, NSString *model, NSString *cpu, NSString *hisn);
NSString *HSupportText(HSupport *s);            // for `hisnctl status`
// The confirmed versions for a processor group, oldest first; "16.5 (Hisn 1.0.0)" when only that older Hisn was confirmed.
NSArray<NSString *> *HSupportConfirmed(id devices, HChip chip, NSString *hisn);
NSArray<NSString *> *HSupportProblems(id devices, HChip chip, NSString *hisn); // versions with a reported problem
#define H_REPORT_END @"end"                                // the last line, so a cut text is noticed
