#import <Foundation/Foundation.h>
#import <sys/types.h>
#import "HCore.h"

#define HISN_VERSION "1.0.0"
#define H_DB      @"/var/jb/usr/share/hisn/hisn-db.json"
#define H_DEVICES @"/var/jb/usr/share/hisn/devices.json"    // where Hisn was tried
#define H_IOC     @"/var/jb/usr/share/hisn/ioc.json"
#define H_ETC     @"/var/jb/etc/hisn"
#define H_POLICY  H_ETC @"/policy.conf"
#define H_STATE   H_ETC @"/state.plist"
#define H_PERMS   H_ETC @"/perms-backup.plist"
#define H_KILL    H_ETC @"/disabled"
// Never under /var/jb/var/mobile: sandboxed apps and WebContent can write there.
#define H_PREFS   @"/var/mobile/Library/Preferences/com.yousef.hisn.plist"
#define H_REQUEST @"/var/mobile/Library/Preferences/com.yousef.hisn.request.plist"
#define H_RESULT  @"/var/mobile/Library/Preferences/com.yousef.hisn.result-%@.json" // verify, safety or restart
#ifndef H_MOBILE
#define H_MOBILE  501                                      // the host test overrides this
#endif
#ifndef H_TRUSTED_UID
#define H_TRUSTED_UID 0                                    // the host test overrides this
#endif

enum { H_OK = 0, H_FAIL = 1, H_USAGE = 2, H_FINDINGS = 3 };

void HOut(NSString *fmt, ...) NS_FORMAT_FUNCTION(1, 2);
void HErr(NSString *fmt, ...) NS_FORMAT_FUNCTION(1, 2);
void HPrintJSON(NSDictionary *obj);
BOOL HNeedRoot(void);
NSString *HRealPath(NSString *path);                       // nil when missing or not a usable path
NSString *HJBRoot(void);                                   // resolved /var/jb, nil if missing
NSData *HReadFile(NSString *path, size_t max, NSString **error); // O_NOFOLLOW, regular files only
NSData *HReadTrusted(NSString *path, size_t max);          // also root-owned and not writable by others
NSData *HReadMobile(NSString *path, size_t max, NSString **error); // like HReadFile, but owned by mobile or root
BOOL HWriteAll(int fd, NSData *data);
int HWaitChild(pid_t pid, int milliseconds);               // exit code; -1 when it failed or had to be killed
BOOL HWriteAtomic(NSString *path, NSData *data, NSString **error); // 0644 root:wheel
NSDictionary *HReadPlist(NSString *path);
NSDictionary *HReadMobilePlist(NSString *path, size_t max, BOOL *broken); // HReadMobile; @{} when missing
NSDictionary *HReadSettings(BOOL *broken);                 // H_PREFS
BOOL HWritePlist(NSString *path, NSDictionary *plist, NSString **error);
id HReadJSON(NSString *path, NSString **error);
int HLockEtc(void);                                           // serialises writers; -1 on failure or after 5 s
NSString *HOSVersion(void);
NSString *HModel(void);
NSString *HBuild(void);                                    // "20F66"
time_t HBootTime(void);                                    // 0 when unknown
NSString *HPlain(NSString *text);                          // text from elsewhere: one line, no control codes, not too long
// Notes are {code, subject, text}: the text is for the terminal, the code for the Settings page to translate.
void HNote(NSMutableArray *notes, NSString *code, NSString *subject, NSString *text);
NSArray *HNoteItems(NSArray *notes);
NSDictionary<NSNumber *, NSString *> *HProcesses(void);    // pid -> executable path

// HPolicy.m
NSString *HDylibPath(NSString *name);                      // nil unless it is installed completely
BOOL HDylibInstalled(NSString *name);
HLib HInstalledLibs(void);                                 // also what else HLib names
NSArray<NSString *> *HMediaBundles(void);                  // apps that HisnMedia is made for, from its own filter file
NSString *HSafeModeMarker(void);                           // nil when not in safe mode
NSDictionary *HCurrentPolicy(BOOL *valid);                 // level 1 defaults when missing/invalid
BOOL HLockdownMissing(NSDictionary *policy);               // it asks for Lockdown Mode for web pages, but WebKit's preference is not set
BOOL HLockScreenIsOff(void);                               // Siri and Today View on the locked phone
BOOL HSyncLockScreen(BOOL want);
BOOL HAirDropAsks(void);                                   // before every file, also from the user's own devices
BOOL HSyncAirDrop(BOOL want);
int HAirDropHelper(NSString *what);                        // as mobile: get, on, off
int HRunAsMobile(const char *op, const char *arg, int input); // the hidden command _mobile; `input` becomes its standard input unless negative
NSArray<NSString *> *HNotApplied(void);                   // settings that are not in use as asked for; "policy": the file is broken
BOOL HApplied(void);                                       // is everything in use that the settings ask for?
int HCmdStatus(BOOL json);
int HCmdApply(NSInteger forcedLevel);
int HCmdSwitch(BOOL disable);
int HCmdCleanup(void);
int HCmdGuard(void);                                       // HGuard.m
BOOL HCrashIsOurStartup(NSData *report);
NSString *HCrashPlace(NSData *report);                     // "HisnWeb.dylib+0x1f0" for such a crash, else nil
int HCmdMobileHelper(NSArray<NSString *> *args);
BOOL HSaveResult(NSString *run, NSData *json);             // writes H_RESULT as mobile
int HCmdRespond(void);                                     // HRespond.m
// HRestart.m: apps that a new start would help. `hidden` gets the processes of parts of iOS that nobody can close.
NSArray<NSDictionary *> *HOldApps(NSArray<NSNumber *> *old, NSDictionary<NSNumber *, NSString *> *procs, NSMutableSet<NSNumber *> *hidden);
BOOL HIsApp(NSString *path);
int HCmdRestart(BOOL json);
NSDictionary *HRestart(void);
// The objects that --json prints.
NSDictionary *HVerify(void);
NSDictionary *HScan(NSString **error);
NSDictionary *HHardenCheck(void);
NSDictionary *HDeviceFacts(NSMutableArray *notes);         // HDevice.m, part of HScan
int HCmdAudit(BOOL json, BOOL all);
int HCmdScan(BOOL json);
int HCmdVerify(BOOL json);
int HCmdReport(void);
int HCmdCheck(BOOL json, NSArray<NSString *> *files);
void HUpdateSymbols(void);                                 // never fatal
int HCmdSymbolsHelper(void);
int HCmdHarden(NSString *mode, BOOL json);
