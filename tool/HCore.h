// Pure logic: no iOS-only API, also compiled by the macOS host test.
#import <Foundation/Foundation.h>
#include "../shared/hisn_policy.h"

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
// features, extras, shared (shared workers), pdf, iokit, xslt, types, hooks, msg.
NSArray<NSString *> *HStateFailures(NSDictionary *policy, NSString *state, BOOL web);
// Compares the state text of HisnWeb (web) or HisnMedia with the policy. nil: matches; "outdated": the process
// still has older settings; "partial": HStateFailures names what is missing.
NSString *HStateProblem(NSDictionary *policy, NSString *state, NSString *os, BOOL web, BOOL on);
// The compatibility report: short lines that a user reads before sending them, and tests/compat/reports.py reads
// afterwards. No app names, no names of files, nothing that belongs to one device only. `facts`: hisn, os, build, model, cpu,
// jailbreak, state (on, off, disabled, safe-mode, stopped), policy, installed, missing (function names), unapplied (setting keys,
// or "policy"), fixes and rows (as in `verify`), services (a number).
NSArray<NSString *> *HReportLines(NSDictionary *facts);
NSString *HProcessor(void);                                // "arm64" or "arm64e"
// Is Hisn confirmed to work on this iOS version and processor type? `devices`: db/devices.json.
BOOL HConfirmed(id devices, NSString *os, NSString *cpu);
NSArray<NSString *> *HConfirmedVersions(id devices, NSInteger major); // of iOS 16, for example, on any processor
#define H_REPORT_END @"end"                                // the last line, so a cut text is noticed
