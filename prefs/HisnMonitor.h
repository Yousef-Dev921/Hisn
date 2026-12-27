// What is really working right now. Foundation only, so it can be tested on macOS with a folder that stands for "/".
//
// Files that everybody may read are read here directly. Checks that need root are requested through a file that launchd
// watches; `hisnctl respond` answers with a result file. Nothing is started from the Settings app.
#import <Foundation/Foundation.h>
#import "HisnLogic.h"
#import "HisnStore.h"

typedef NS_ENUM(NSInteger, HisnState) { // the first one that is true wins
    HisnStateMissing,       // files of Hisn are missing
    HisnStateSafeMode,
    HisnStateStoppedItself, // by the crash guard
    HisnStateKilled,        // by `hisnctl disable`
    HisnStateApplying,      // settings saved a moment ago, not in use yet
    HisnStateNotApplied,
    HisnStateOff,           // by the switch
    HisnStateChecking,
    HisnStateCheckFailed,
    HisnStateReboot,        // a service of iOS has old settings; only a userspace reboot helps
    HisnStateReopen,        // some open app has old settings
    HisnStateNotLoaded,     // some open app runs without Hisn, and a new start changes nothing
    HisnStateUnsupported,   // some part could not be installed
    HisnStateNothingOpen,
    HisnStateWorking,
};

// One row of Open Apps.
@interface HisnApp : NSObject
@property (nonatomic, copy) NSString *name;     // "web", or the last part of the bundle id
@property (nonatomic, copy) NSString *result;   // active, off, outdated, partial, not_loaded, unknown, native_lockdown, rwx, rwx_unknown, not_started
@property (nonatomic, copy) NSSet<NSString *> *failures;
@property (nonatomic) NSInteger rejectedImages;
@property (nonatomic, readonly) BOOL needsAttention;
@end

// One fix of HisnFix.dylib: the number of running programs in which it is on, could not be installed, or is missing
// because they started with older settings; and what it has rejected in them.
@interface HisnFix : NSObject
@property (nonatomic, copy) NSString *key;      // of the policy
@property (nonatomic) BOOL on;                  // asked for, and needed on this iOS version
@property (nonatomic) NSInteger covered, failed, old, refused, without; // without: something keeps Hisn out of the program that needs it
@end

// An open app that a new start would help.
@interface HisnOldApp : NSObject
@property (nonatomic, copy) NSString *title, *bundle; // bundle: empty for a service or a web page whose app is not known
@property (nonatomic) BOOL paused;                    // in the background, so Hisn may restart it
@end

@interface HisnVerify : NSObject
@property (nonatomic, copy) NSArray<HisnOldApp *> *oldApps;
@property (nonatomic, copy) NSArray<HisnApp *> *apps;
@property (nonatomic, copy) NSArray<HisnFix *> *fixes;
@property (nonatomic) BOOL notApplied;          // something asked for is not in use: the policy, Lockdown Mode for web pages, the lock screen or AirDrop
@property (nonatomic, copy) NSArray<NSString *> *withoutFixes; // programs that use the network but have not loaded HisnFix
@property (nonatomic, copy) NSArray<NSString *> *rebootFor;    // services of iOS that get the current settings only with a userspace reboot
@property (nonatomic, copy) NSArray<NSString *> *report;       // the lines of `hisnctl report`
@property (nonatomic, strong) NSDate *finished;
- (NSUInteger)openCount;                        // without apps that iOS only prepared
- (NSUInteger)workingCount;
- (NSArray<NSString *> *)failedFixes;           // keys
- (BOOL)canRestart;                             // is one of oldApps paused?
@end

@interface HisnFinding : NSObject
@property (nonatomic, copy) NSString *kind, *subject;
@end

@interface HisnSafety : NSObject
@property (nonatomic) BOOL hasScan, hasHarden, hasProfiles, shutdownChecked; // NO: do not claim that it is fine
@property (nonatomic, copy) NSArray<HisnFinding *> *findings;  // kind: path, file_hash, process_name, process_path, loaded_image, shutdown
@property (nonatomic, copy) NSArray<HisnFinding *> *profiles;  // kind: profile, mdm, root_certificate
@property (nonatomic, copy) NSArray<HisnFinding *> *notes;     // kind: a code; subject may be nil
@property (nonatomic, copy) NSArray<NSString *> *accessRisks;  // ssh_password, ssh_root_login, default_password_root...
@property (nonatomic) NSInteger paths, hashes, shutdownEntries, fixableFiles, manualFiles;
@property (nonatomic, strong) NSDate *finished;
- (NSUInteger)reviewCount;
@end

@interface HisnMonitor : NSObject
+ (instancetype)shared;
- (instancetype)initWithRoot:(NSString *)root version:(NSString *)version clock:(NSTimeInterval (^)(void))clock; // for tests

@property (nonatomic, readonly) HisnStore *store;
@property (nonatomic, readonly) NSString *version;             // "16.5"
@property (nonatomic, copy) NSString *model, *build;            // "iPhone14,7", "20F66"; a test sets those of an iPhone
@property (nonatomic, readonly) HSupport *support;              // what is known about Hisn on this version
@property (nonatomic, readonly) BOOL confirmed;                 // this Hisn is confirmed on this iOS version and processor type
@property (nonatomic, readonly) HChip chip;
- (NSArray<NSString *> *)confirmedFor:(HChip)chip;              // iOS versions
- (NSArray<NSString *> *)problemsFor:(HChip)chip;               // iOS versions
@property (nonatomic, readonly) BOOL otherJailbreak;            // not Dopamine
@property (nonatomic, readonly) BOOL hasLockdownMode;           // iOS 16 and later
@property (nonatomic, readonly) NSInteger daysSinceRestart;

- (void)refresh;                          // cheap; pages call it twice a second while they are visible
@property (nonatomic, readonly) NSUInteger changes; // grows when something below may have changed
@property (nonatomic, readonly) HisnState state;
@property (nonatomic, readonly) NSArray<NSString *> *missing;   // file names
@property (nonatomic, readonly) HLib installed;                 // also which of WebKit's switches exist here
@property (nonatomic, readonly) NSDictionary<NSString *, NSString *> *policy; // the one in use; off while nothing runs
@property (nonatomic, readonly) BOOL running;                   // is any protection working at all?

- (void)check:(NSString *)run;            // verify, safety, restart (ends paused old apps, then verifies) or enable
- (void)checkAgain:(NSString *)run;                 // also when one is running that began too early
- (BOOL)isChecking:(NSString *)run;
- (NSString *)errorFor:(NSString *)run;   // string key, or nil
@property (nonatomic, readonly) HisnVerify *verify;             // nil when there is no current result
@property (nonatomic, readonly) HisnSafety *safety;             // the last one, also from earlier days

- (id)database;                           // parsed JSON; slow, not for the main thread
- (NSString *)reportWith:(NSArray<NSString *> *)web;  // the compatibility report as one text; nil without a check. web: from HisnProbeLines
@end

HisnVerify *HisnParseVerify(id json);     // nil when unusable
HisnSafety *HisnParseSafety(id scan, id harden);
NSArray<NSString *> *HisnProbeLines(id json);    // from the text that Resources/probe.html answers; nil when unusable
