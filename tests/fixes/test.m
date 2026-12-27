// Tests of fixes/fix_*.c on the Mac. Every fix is linked in as it is; this file stands in for HisnFix.c, for the hooking
// library and for Apple's private classes. No malformed input is used: far points go to a stand-in, never to CoreGraphics.
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#import <compression.h>
#import <objc/runtime.h>
#import <dlfcn.h>
#import <sqlite3.h>
#include "../../fixes/fix.h"
#include "substrate.h"

static int failures, checks;
#define CHECK(x) do { checks++; if (!(x)) { failures++; printf("FAIL line %d: %s\n", __LINE__, #x); } } while (0)

static unsigned refused[HISN_FIX_COUNT];
static const char *program = "";
void hisn_fix_refused(hisn_fix_id id) { refused[id]++; }
static bool in_bundle;
const char *hisn_fix_program(void) { return program; }
bool hisn_fix_in_bundle(void) { return in_bundle; }

// what the fixes hook: the new function by the old one
static struct { void *from, *to; } hooks[32];
static int hook_count;
static int trusting_open(const char *path, sqlite3 **db, int flags, const char *vfs) {   // an SQLite that allows everything, whatever this Mac does by itself
    int rc = sqlite3_open_v2(path, db, flags, vfs);
    if (!rc) { sqlite3_db_config(*db, SQLITE_DBCONFIG_TRUSTED_SCHEMA, 1, NULL); sqlite3_db_config(*db, SQLITE_DBCONFIG_ENABLE_TRIGGER, 1, NULL); sqlite3_db_config(*db, SQLITE_DBCONFIG_ENABLE_VIEW, 1, NULL); sqlite3_db_config(*db, SQLITE_DBCONFIG_DEFENSIVE, 0, NULL); }
    return rc;
}
void MSHookFunction(void *symbol, void *replace, void **result) {
    for (int i = 0; i < hook_count; i++) if (hooks[i].from == symbol) { hooks[i].to = replace; *result = symbol; return; }
    hooks[hook_count].from = symbol; hooks[hook_count].to = replace; hook_count++;
    *result = symbol == dlsym(RTLD_DEFAULT, "sqlite3_open_v2") ? (void *)trusting_open : symbol;
}
static void *hooked(void *symbol) { for (int i = 0; i < hook_count; i++) if (hooks[i].from == symbol) return hooks[i].to; return NULL; }

// ---------------------------------------------------------------- list
static void test_list(void) {
    const char *names[] = {
#define X(id, name, key, mitigation, first, cve, since, fixed, program) name,
        HISN_FIX_LIST(X)
#undef X
    };
    size_t room = strlen("HISNFIX1:") + strlen("us=") + 20;
    for (int i = 0; i < HISN_FIX_COUNT; i++) {
        room += strlen(names[i]) + strlen("=-1,4294967295;");
        for (int j = 0; j < i; j++) CHECK(strcmp(names[i], names[j]));
        CHECK(!strpbrk(names[i], "=;,"));
    }
    CHECK(room < HISN_FIX_STATE);
#define X(id, name, key, mitigation, first, cve, since, fixed, program) CHECK(hisn_fix_##id.install && hisn_fix_##id.library[0] == '/' && first >= 1 && first <= 3);
    HISN_FIX_LIST(X)
#undef X
}

// ---------------------------------------------------------------- usb
static BOOL device_locked;
static int passed_on;
@interface MCPasscodeManager : NSObject
@end
@implementation MCPasscodeManager
+ (id)sharedManager { static id m; return m = m ?: [self new]; }
- (BOOL)isDeviceLocked { return device_locked; }
@end
@interface MCProfileServicer : NSObject
@end
@implementation MCProfileServicer
- (void)setParametersForSettingsByType:(id)t configurationUUID:(id)u toSystem:(BOOL)s user:(BOOL)m passcode:(id)p credentialSet:(id)c completion:(void (^)(NSError *))done {
    CHECK([t isKindOfClass:NSObject.class] && [u isEqual:@"uuid"] && s && !m && [p isEqual:@"code"] && [c isEqual:@"set"]);
    passed_on++;
    if (done) done(nil);
}
@end
static NSError *change(id byType) {
    __block NSError *e = nil;
    __block int answers = 0;
    [[MCProfileServicer new] setParametersForSettingsByType:byType configurationUUID:@"uuid" toSystem:YES user:NO passcode:@"code" credentialSet:@"set" completion:^(NSError *x) { e = x; answers++; }];
    CHECK(answers == 1); // the caller waits for exactly one answer
    return e;
}
static void test_usb(void) {
    program = "profiled"; CHECK(hisn_fix_USB.here()); program = "profiledx"; CHECK(!hisn_fix_USB.here());
    CHECK(hisn_fix_USB.install());
    NSDictionary *usb = @{@"restrictedBool": @{@"allowUSBRestrictedMode": @{@"value": @YES}}}, *other = @{@"restrictedBool": @{@"allowCamera": @{@"value": @YES}}, @"restrictedValue": @{}};
    device_locked = NO; passed_on = 0;
    CHECK(!change(usb) && !change(other) && !change(@{}) && passed_on == 3 && !refused[HISN_FIX_USB]);
    device_locked = YES;
    CHECK(!change(other) && !change(@{@"restrictedBool": @"text"}) && !change(@[]) && passed_on == 6 && !refused[HISN_FIX_USB]); // the locked device may still change the rest
    NSError *e = change(usb);
    CHECK(e.code == 28006 && [e.domain isEqual:@"MCSettingsErrorDomain"] && passed_on == 6 && refused[HISN_FIX_USB] == 1);
    [[MCProfileServicer new] setParametersForSettingsByType:usb configurationUUID:@"uuid" toSystem:YES user:NO passcode:@"code" credentialSet:@"set" completion:nil];
    CHECK(refused[HISN_FIX_USB] == 2);
}

// ---------------------------------------------------------------- resend
@interface IMMessageItem : NSObject
@property BOOL isFromMe;
@end
@implementation IMMessageItem
@end
@interface IMDMessageStore : NSObject
@end
@implementation IMDMessageStore
+ (id)sharedInstance { static id m; return m = m ?: [self new]; }
- (id)messageWithGUID:(NSString *)g {
    if ([g isEqual:@"unknown"]) return nil;
    if ([g isEqual:@"odd"]) return @"no message";
    IMMessageItem *m = [IMMessageItem new]; m.isFromMe = [g isEqual:@"mine"]; return m;
}
@end
@interface MessageServiceSession : NSObject
@end
@implementation MessageServiceSession
- (void)_reAttemptMessageDeliveryForGUID:(id)g toIdentifier:(id)t fromIdentifier:(id)f fromIDSID:(id)i isReflection:(BOOL)r shouldShowError:(BOOL)s cacheFlushError:(BOOL)c imdAccount:(id)a {
    (void)g; CHECK([t isEqual:@"to"] && [f isEqual:@"from"] && [i isEqual:@"id"] && r && !s && c && [a isEqual:@"account"]);
    passed_on++;
}
@end
static void test_resend(void) {
    program = "imagent"; CHECK(hisn_fix_RESEND.here()); program = "MobileSMS"; CHECK(!hisn_fix_RESEND.here());
    CHECK(hisn_fix_RESEND.install());
    passed_on = 0;
    for (NSString *g in @[@"mine", @"unknown", @"odd", @"theirs", @"mine"])
        [[MessageServiceSession new] _reAttemptMessageDeliveryForGUID:g toIdentifier:@"to" fromIdentifier:@"from" fromIDSID:@"id" isReflection:YES shouldShowError:NO cacheFlushError:YES imdAccount:@"account"];
    CHECK(passed_on == 4 && refused[HISN_FIX_RESEND] == 1);
}

// ---------------------------------------------------------------- 3D models
@interface ThumbnailParent : NSObject
@end
@implementation ThumbnailParent
- (void)provideThumbnailForFileRequest:(id)r completionHandler:(void (^)(id, NSError *))done { done(r, nil); }
@end
static void test_model(void) {
    Class thumb = objc_allocateClassPair(ThumbnailParent.class, "ASVAssetThumbnail.ThumbnailProvider", 0), view = objc_allocateClassPair(NSObject.class, "AssetViewer.PreviewViewController", 0);
    objc_registerClassPair(thumb); objc_registerClassPair(view);
    program = "ASVAssetThumbnail"; CHECK(hisn_fix_MODEL.here() && hisn_fix_MODEL.install());
    __block NSError *e = nil; __block id got = @"none";
    [(ThumbnailParent *)[thumb new] provideThumbnailForFileRequest:@"file" completionHandler:^(id x, NSError *y) { got = x; e = y; }];
    CHECK(!got && e.code == NSFeatureUnsupportedError && [e.domain isEqual:NSCocoaErrorDomain]);
    [[ThumbnailParent new] provideThumbnailForFileRequest:@"file" completionHandler:^(id x, NSError *y) { got = x; e = y; }];
    CHECK([got isEqual:@"file"] && !e && refused[HISN_FIX_MODEL] == 1); // other providers with the same parent keep working
    program = "ASVAssetViewer"; CHECK(hisn_fix_MODEL.here() && !hisn_fix_MODEL.install()); // the method is missing: said, not hidden
    program = "QuickLookUIService"; CHECK(!hisn_fix_MODEL.here());
}

// ---------------------------------------------------------------- letters
static bool empty_path;
static int drawn;
// has the name of the private function, so the fix finds this one and not the one of CoreGraphics
__attribute__((used, visibility("default"))) void *CGGlyphBitmapCreateWithPathAndDilation(CGPathRef p, uintptr_t a, uintptr_t b, uintptr_t c, uintptr_t d, uintptr_t e, uintptr_t f, uintptr_t g, double p0, double p1, double p2, double p3, double p4, double p5, double p6, double p7) {
    CHECK(a == 1 && b == 2 && c == 3 && d == 4 && e == 5 && f == 6 && g == 7 && p0 == .5 && p1 == 1.5 && p2 == 2.5 && p3 == 3.5 && p4 == 4.5 && p5 == 5.5 && p6 == 6.5 && p7 == 7.5);
    empty_path = !p || CGPathIsEmpty(p); drawn++;
    return (void *)0x1234;
}
static bool goes_through(CGPathRef p) { // is the outline handed on as it is?
    void *f = dlsym(RTLD_DEFAULT, "CGGlyphBitmapCreateWithPathAndDilation");
    unsigned before = refused[HISN_FIX_GLYPH]; int n = drawn;
    void *r = ((__typeof__(&CGGlyphBitmapCreateWithPathAndDilation))hooked(f))(p, 1, 2, 3, 4, 5, 6, 7, .5, 1.5, 2.5, 3.5, 4.5, 5.5, 6.5, 7.5);
    CHECK(r == (void *)0x1234 && drawn == n + 1);
    bool kept = refused[HISN_FIX_GLYPH] == before;
    CHECK(kept || empty_path);
    return kept;
}
static CGPathRef letter(double x, double y, int kind) {
    CGMutablePathRef p = CGPathCreateMutable();
    CGPathMoveToPoint(p, NULL, kind == 0 ? x : 1, kind == 0 ? y : 1);
    CGPathAddLineToPoint(p, NULL, kind == 1 ? x : 5, kind == 1 ? y : 1);
    CGPathAddQuadCurveToPoint(p, NULL, kind == 2 ? x : 6, kind == 2 ? y : 3, 5, 5);
    CGPathAddCurveToPoint(p, NULL, 4, 6, kind == 3 ? x : 3, kind == 3 ? y : 6, 1, 5);
    CGPathCloseSubpath(p);
    return p;
}
static void only_numbers(void *info, const CGPathElement *e) {
    int n = e->type == kCGPathElementCloseSubpath ? 0 : e->type == kCGPathElementAddCurveToPoint ? 3 : e->type == kCGPathElementAddQuadCurveToPoint ? 2 : 1;
    for (int i = 0; i < n; i++) if (!isfinite(e->points[i].x) || !isfinite(e->points[i].y)) *(bool *)info = false;
}
static bool ordinary(CGPathRef p) { bool yes = true; CGPathApply(p, &yes, only_numbers); return yes; }
static void test_glyph(void) {
    void *f = dlsym(RTLD_DEFAULT, "CGGlyphBitmapCreateWithPathAndDilation");
    CHECK(f == (void *)CGGlyphBitmapCreateWithPathAndDilation);
    CHECK(hisn_fix_GLYPH.install());
    CHECK(goes_through(NULL));
    for (int kind = 0; kind < 4; kind++) {
        for (NSNumber *v in @[@0, @-3.5, @500, @65536, @-65536]) { CGPathRef p = letter(v.doubleValue, 2, kind), q = letter(2, v.doubleValue, kind); CHECK(goes_through(p) && goes_through(q)); CGPathRelease(p); CGPathRelease(q); }
        for (NSNumber *v in @[@65537, @-65537]) { CGPathRef p = letter(v.doubleValue, 2, kind), q = letter(2, v.doubleValue, kind); CHECK(!goes_through(p) && !goes_through(q)); CGPathRelease(p); CGPathRelease(q); }
        // CoreGraphics itself drops some points that are no numbers; whatever it keeps must not get through
        for (NSNumber *v in @[@(NAN), @(INFINITY), @(-INFINITY)]) { CGPathRef p = letter(v.doubleValue, 2, kind), q = letter(2, v.doubleValue, kind); CHECK(goes_through(p) == ordinary(p) && goes_through(q) == ordinary(q)); CGPathRelease(p); CGPathRelease(q); }
    }
}

// ---------------------------------------------------------------- web pages: animations, history, colours
// Stand-ins for WebKit's functions. A JavaScript value is a number here; 0 means that an exception is waiting.
static struct { uint64_t effect, target; int effects, targets, commits, colours; bool inside; uint64_t inner; } web;
static uint64_t js_effect(void *global, uint64_t animation, void *name) { CHECK(global == &web && animation == 77 && !name); web.effects++; return web.effect; }
static void *js_to_animation(const void *vm, uint64_t v) { CHECK(vm == &web.commits); return v == 77 ? &web : NULL; }
__attribute__((used, visibility("default"))) const void *JSContextGetGroup(const void *global) { CHECK(global == &web); return &web.commits; }
static bool js_set_target(void *global, uint64_t effect, uint64_t target, void *name) { CHECK(global == &web && (effect == 5 || effect == 6 || effect == 9) && name == &web); web.target = effect * 100 + target; web.targets++; return target != 1; }
static bool set_now(uint64_t effect, uint64_t target) { return ((__typeof__(&js_set_target))hooked((void *)js_set_target))(&web, effect, target, &web); }
static uint64_t js_commit(void *global, uint64_t *frame) {
    CHECK(global == &web); web.commits++;
    if (!web.inside) return 10;
    int n = web.targets;                                          // from here on code of the page, in the middle
    CHECK(set_now(5, 9) && web.targets == n);                     // the animation that is being written: not now
    CHECK(set_now(6, 8) && web.targets == n + (web.inner != 6) && !set_now(9, 1));   // any other one: as always
    if (!web.inner) {                                             // and a second call, for another animation
        web.inner = web.effect = 6;
        CHECK(((__typeof__(&js_commit))hooked((void *)js_commit))(global, frame) == 10);
        web.inner = 0; web.effect = 5; n = web.targets;
        CHECK(set_now(6, 7) && web.targets == n + 1 && set_now(5, 7) && web.targets == n + 1);
    }
    return 10;
}
static _Atomic(unsigned) *page_state;   // the page's own hold on the object
static unsigned during, let_go;
static void same_document(void *loader, const void *url, _Atomic(unsigned) *state, bool is_new) {
    CHECK(loader == &web && url == &during && is_new && state == page_state);
    if (state) { during = *state; *state -= let_go; }
}
static void set_colour(void *c, const void *space) { (void)c; (void)space; web.colours++; }
static bool symbols_found;
void *hisn_fix_symbol(hisn_sym s) {
    if (!symbols_found) return NULL;
    return s == HISN_SYM_COMMIT_STYLES ? (void *)js_commit : s == HISN_SYM_GET_EFFECT ? (void *)js_effect : s == HISN_SYM_TO_ANIMATION ? (void *)js_to_animation : s == HISN_SYM_SET_TARGET ? (void *)js_set_target
         : s == HISN_SYM_SAME_DOCUMENT ? (void *)same_document : s == HISN_SYM_SET_COLOR ? (void *)set_colour : NULL;
}
#include "../../shared/hisn_policy.h"
static void test_symbols(void) {   // the file with the places of WebKit's functions (shared/hisn_symcache.c)
    static char text[HISN_SYMS_MAX], copy[HISN_SYMS_MAX];
    const char *head = "dsc=X n=1";
    char *kit = (char *)0x100000000, *core = (char *)0x200000000;
    snprintf(text, sizeof text, "%s\n", head);
    for (int i = 0; i < HISN_SYM_COUNT; i++) snprintf(text + strlen(text), sizeof text - strlen(text), "%x %s\n", 0x1000 + i * 4, hisn_sym_name((hisn_sym)i));
    strlcat(text, "0 backup.files\n0 backup.restore\n", sizeof text);
    CHECK(!hisn_symcache_whole(text, strlen(text)) && hisn_symcache_seal(text, sizeof text) && hisn_symcache_whole(text, strlen(text)));
    size_t n = strlen(text);
    CHECK(n * 2 < sizeof text);   // room for more names
    hisn_symbols s;
    memcpy(copy, text, n + 1);
    CHECK(hisn_symcache_parse(copy, n, head, kit, core, &s));
    for (int i = 0; i < HISN_SYM_COUNT; i++) CHECK(s.fn[i] == (i >= HISN_SYM_WEBCORE_FIRST ? core : kit) + 0x1000 + i * 4);
    memcpy(copy, text, n + 1); CHECK(!hisn_symcache_parse(copy, n, "dsc=Y n=1", kit, core, &s) && !s.fn[0]);   // another iOS
    int accepted = 0;
    for (size_t i = 0; i < n; i++) {   // cut anywhere, or one letter changed anywhere: nothing is used
        memcpy(copy, text, i); copy[i] = 0; accepted += hisn_symcache_parse(copy, i, head, kit, core, &s);
        memcpy(copy, text, n + 1); copy[i] ^= 1; accepted += hisn_symcache_parse(copy, n, head, kit, core, &s);
    }
    CHECK(!accepted);
    snprintf(copy, sizeof copy, "%s\n1001 %s\n", head, hisn_sym_name(0));   // not where a function can begin
    CHECK(hisn_symcache_seal(copy, sizeof copy) && hisn_symcache_parse(copy, strlen(copy), head, kit, core, &s) && !s.fn[0]);
    CHECK(!hisn_symcache_seal(copy, strlen(copy) + 5));
    char a[64], b[64]; CHECK(hisn_symcache_header(a) && hisn_symcache_header(b) && !strcmp(a, b) && strlen(a) == 51);
}
static void test_web(void) {
    const hisn_fix *all[] = {&hisn_fix_ANIMATION, &hisn_fix_HISTORY, &hisn_fix_COLOR};
    for (int i = 0; i < 3; i++) {
        for (NSString *n in @[@"com.apple.WebKit.WebContent", @"com.apple.WebKit.WebContent.CaptivePortal", @"com.apple.WebKit.WebContent.Development"]) { program = n.UTF8String; CHECK(all[i]->here()); }
        for (NSString *n in @[@"com.apple.WebKit.GPU", @"com.apple.WebKit.Networking", @"MobileSafari", @""]) { program = n.UTF8String; CHECK(!all[i]->here()); }
        int before = hook_count;
        symbols_found = false; CHECK(!all[i]->install() && hook_count == before);   // a version with other names: nothing is changed
        symbols_found = true;  CHECK(all[i]->install() && hook_count == before + (i ? 1 : 2));
    }
    // animations: the effect is asked for before the work starts, only from a real animation, and an exception ends it
    uint64_t frame[6] = {0, 0, 0, 0, 1, 77};
    __typeof__(&js_commit) commit = (__typeof__(commit))hooked((void *)js_commit);
    __typeof__(&js_set_target) set = (__typeof__(set))hooked((void *)js_set_target);
    web.effect = 5; CHECK(commit(&web, frame) == 10 && web.effects == 1 && web.commits == 1);
    frame[5] = 8; CHECK(commit(&web, frame) == 10 && web.effects == 1 && web.commits == 2);             // not an animation: WebKit says so itself
    frame[5] = 77; web.effect = 0; CHECK(!commit(&web, frame) && web.commits == 2);
    web.effect = 2; CHECK(commit(&web, frame) == 10 && web.commits == 3);                               // no effect
    // the target can be set before and after, not while the work goes on, also not after a second one inside the first
    web.effect = 5; CHECK(set(&web, 5, 6, &web) && !set(&web, 5, 1, &web) && set(&web, 5, 6, &web) && web.targets == 3);
    web.inside = true; CHECK(commit(&web, frame) == 10 && web.commits == 5 && refused[HISN_FIX_ANIMATION] == 4);
    web.inside = false; CHECK(set(&web, 5, 7, &web) && web.target == 507);
    // history: one more hold during the call, the same number as before afterwards
    __typeof__(&same_document) load = (__typeof__(load))hooked((void *)same_document);
    _Atomic(unsigned) count = 3;
    page_state = &count; let_go = 0; load(&web, &during, &count, true); CHECK(during == 4 && count == 3);
    let_go = 2; load(&web, &during, &count, true); CHECK(during == 4 && count == 1 && !refused[HISN_FIX_HISTORY]);
    let_go = 1; load(&web, &during, &count, true); CHECK(during == 2 && count == 1 && refused[HISN_FIX_HISTORY] == 1);   // the page let go of it: still there
    page_state = NULL; load(&web, &during, NULL, true);
    // colours: the request ends here
    ((__typeof__(&set_colour))hooked((void *)set_colour))(&web, &count); CHECK(!web.colours && refused[HISN_FIX_COLOR] == 1);
}

// ---------------------------------------------------------------- backups
static NSString *asked; static BOOL looks_like_database; static int opened_with;
@interface MBSQLiteFileHandle : NSObject
@property NSString *path;
@end
@implementation MBSQLiteFileHandle
+ (BOOL)isSQLiteFileHandle:(MBSQLiteFileHandle *)h result:(BOOL *)r error:(NSError **)e { asked = h.path; if (!h) return NO; *r = looks_like_database; return YES; }
static BOOL open_and_read(NSString *path) {   // what is allowed while the backup copies, seen through SQLite itself
    sqlite3 *db = NULL;
    int (*open)(const char *, sqlite3 **, int, const char *) = (__typeof__(open))hooked(dlsym(RTLD_DEFAULT, "sqlite3_open_v2"));
    if (open(path.fileSystemRepresentation, &db, SQLITE_OPEN_READWRITE, NULL)) { sqlite3_close(db); return NO; }
    int now[4] = {0};
    sqlite3_db_config(db, SQLITE_DBCONFIG_TRUSTED_SCHEMA, -1, &now[0]); sqlite3_db_config(db, SQLITE_DBCONFIG_ENABLE_TRIGGER, -1, &now[1]); sqlite3_db_config(db, SQLITE_DBCONFIG_ENABLE_VIEW, -1, &now[2]); sqlite3_db_config(db, SQLITE_DBCONFIG_DEFENSIVE, -1, &now[3]);
    opened_with = now[0] * 1000 + now[1] * 100 + now[2] * 10 + now[3];
    return sqlite3_close(db) == SQLITE_OK;
}
+ (BOOL)copySQLiteFileAtPath:(NSString *)a toPath:(NSString *)b timeout:(double)t error:(NSError **)e { CHECK([b isEqual:@"to"] && t == 2.5 && !e); return open_and_read(a); }
+ (BOOL)compactSQLiteDatabaseAtPath:(NSString *)a toPath:(NSString *)b error:(NSError **)e { CHECK([b isEqual:@"to"] && !e); return open_and_read(a); }
@end
static int answers_sent; static NSError *answer_sent; static int restores;
@interface MBDeviceManager : NSObject
@end
@implementation MBDeviceManager
- (void)_handleRestoreMessage:(id)m { restores++; }
- (void)_handleBackupMessage:(id)m { restores += 100; }
- (void)_sendResponseMessageWithError:(NSError *)e { answers_sent++; answer_sent = e; }
@end
static BOOL is_database(NSString *path) {
    MBSQLiteFileHandle *h = [MBSQLiteFileHandle new]; h.path = path;
    BOOL r = NO;
    CHECK([MBSQLiteFileHandle isSQLiteFileHandle:h result:&r error:nil] && [asked isEqual:path]);
    return r;
}
static void test_backup(void) {
    for (NSString *n in @[@"backupd", @"BackupAgent2"]) { program = n.UTF8String; CHECK(hisn_fix_BACKUP.here()); CHECK(hisn_fix_RESTORE.here() == [n isEqual:@"BackupAgent2"]); }
    program = "MobileMail"; CHECK(!hisn_fix_BACKUP.here() && !hisn_fix_RESTORE.here());
    CHECK(hisn_fix_BACKUP.install());
    NSString *home = [NSTemporaryDirectory() stringByAppendingPathComponent:[@"hisn-backup-" stringByAppendingString:NSUUID.UUID.UUIDString]];
    NSString *(^file)(NSString *, int) = ^(NSString *name, int age) {   // an ordinary database that was changed so many seconds ago
        NSString *p = [home stringByAppendingPathComponent:name];
        [NSFileManager.defaultManager createDirectoryAtPath:p.stringByDeletingLastPathComponent withIntermediateDirectories:YES attributes:nil error:nil];
        sqlite3 *db = NULL;
        CHECK(!sqlite3_open(p.fileSystemRepresentation, &db) && !sqlite3_exec(db, "CREATE TABLE IF NOT EXISTS t(a)", NULL, NULL, NULL) && !sqlite3_close(db));
        [NSFileManager.defaultManager setAttributes:@{NSFileModificationDate: [NSDate dateWithTimeIntervalSinceNow:-age]} ofItemAtPath:p error:nil];
        return p;
    };
    looks_like_database = YES;
    for (NSString *f in @[@"mobile/Library/SMS/Attachments/a/b/x.db", @"mobile/Library/Mail/MessageData/7/x.db", @"mobile/Containers/Data/Application/U/Documents/Inbox/x.db", @"mobile/Containers/Shared/AppGroup/U/File Provider Storage/x.db", @"mobile/Media/Downloads/x.db"]) {
        CHECK(!is_database(file(f, 0)) && !is_database(file(f, 9999)));   // received files
    }
    // Everything else goes Apple's way, which leaves out what was deleted: databases of iOS and of apps
    for (NSString *f in @[@"mobile/Library/SMS/sms.db", @"mobile/Library/Mail/Envelope Index", @"mobile/Library/Notes/x.db", @"root/x.db", @"mobile/Containers/Shared/AppGroup/U/x.db", @"mobile/Containers/Data/Application/U/Documents/x.db"])
        for (NSNumber *age in @[@0, @9999]) CHECK(is_database(file(f, age.intValue)));
    NSString *app = [home stringByAppendingPathComponent:@"mobile/Containers/Shared/AppGroup/U/x.db"];
    looks_like_database = NO; CHECK(!is_database(app) && !is_database([home stringByAppendingPathComponent:@"root/x.db"]));
    BOOL r = YES; CHECK(![MBSQLiteFileHandle isSQLiteFileHandle:nil result:&r error:nil] && r);
    // while the backup copies or shrinks a database, nothing that is written in the file runs; other uses are not changed
    CHECK([MBSQLiteFileHandle copySQLiteFileAtPath:app toPath:@"to" timeout:2.5 error:nil] && opened_with == 1);
    CHECK([MBSQLiteFileHandle compactSQLiteDatabaseAtPath:app toPath:@"to" error:nil] && opened_with == 1);
    CHECK(open_and_read(app) && opened_with == 1110);
    CHECK(![MBSQLiteFileHandle copySQLiteFileAtPath:@"/none/x.db" toPath:@"to" timeout:2.5 error:nil]);
    [NSFileManager.defaultManager removeItemAtPath:home error:nil];
    // restoring from a computer: one answer with an error, nothing else
    CHECK(hisn_fix_RESTORE.install());
    [[MBDeviceManager new] _handleRestoreMessage:@{@"Options": @{}}];
    CHECK(!restores && answers_sent == 1 && [answer_sent.domain isEqual:@"MBErrorDomain"] && answer_sent.code == 1 && answer_sent.localizedDescription.length > 20 && refused[HISN_FIX_RESTORE] == 1);
    [[MBDeviceManager new] _handleBackupMessage:@{}]; CHECK(restores == 100 && answers_sent == 1);
}

// ---------------------------------------------------------------- brotli
typedef struct { __typeof__(&compression_stream_init) init; __typeof__(&compression_stream_process) process; __typeof__(&compression_stream_destroy) destroy; } stream_functions;
static NSData *unpack(stream_functions f, NSData *packed, compression_algorithm a, size_t in, size_t out, compression_status *last) {
    compression_stream s;
    memset(&s, 0x55, sizeof s);
    *last = COMPRESSION_STATUS_ERROR;
    if (f.init(&s, COMPRESSION_STREAM_DECODE, a) != COMPRESSION_STATUS_OK) return nil;
    NSMutableData *all = [NSMutableData data], *room = [NSMutableData dataWithLength:out];
    size_t at = 0, idle = 0;
    s.src_size = 0;
    do {
        if (!s.src_size) { size_t n = MIN(in, packed.length - at); s.src_ptr = at ? (const uint8_t *)packed.bytes + at : packed.bytes; s.src_size = n; at += n; }
        s.dst_ptr = room.mutableBytes; s.dst_size = out;
        size_t before = s.src_size;
        *last = f.process(&s, at == packed.length ? COMPRESSION_STREAM_FINALIZE : 0);
        [all appendBytes:room.bytes length:out - s.dst_size];
        idle = s.dst_size == out && s.src_size == before && at == packed.length ? idle + 1 : 0;
    } while (*last == COMPRESSION_STATUS_OK && idle < 3);
    CHECK(f.destroy(&s) == COMPRESSION_STATUS_OK);
    return all;
}
// The usual loop of an app: go on as long as the answer is OK. Nothing else ends it, so an answer that stays OK hangs the app.
static NSData *until_not_ok(stream_functions f, NSData *packed, size_t in, size_t out, size_t *turns, compression_status *last) {
    compression_stream s;
    NSMutableData *all = [NSMutableData data], *room = [NSMutableData dataWithLength:out];
    size_t at = 0;
    if (f.init(&s, COMPRESSION_STREAM_DECODE, COMPRESSION_BROTLI) != COMPRESSION_STATUS_OK) return nil;
    s.src_size = 0; s.src_ptr = packed.bytes;
    do {
        if (!s.src_size) { size_t n = MIN(in, packed.length - at); s.src_ptr = at ? (const uint8_t *)packed.bytes + at : packed.bytes; s.src_size = n; at += n; }
        s.dst_ptr = room.mutableBytes; s.dst_size = out;
        *last = f.process(&s, at == packed.length ? COMPRESSION_STREAM_FINALIZE : 0);
        [all appendBytes:room.bytes length:out - s.dst_size];
    } while (*last == COMPRESSION_STATUS_OK && ++*turns < 200000);
    f.destroy(&s);
    return all;
}
static void test_brotli(void) {
    program = "locationd"; CHECK(!hisn_fix_BROTLI.here() && !hisn_fix_GLYPH.here());
    program = "nsurlsessiond"; CHECK(hisn_fix_BROTLI.here() && !hisn_fix_GLYPH.here());
    in_bundle = true; program = "AnyApp"; CHECK(hisn_fix_BROTLI.here() && hisn_fix_GLYPH.here());
    // an ordinary app: the one call is taken over too (CoreText unpacks WOFF2 fonts with it in any program)
    CHECK(hisn_fix_BROTLI.install() && hooked((void *)compression_decode_buffer));
    if (hooked((void *)compression_decode_buffer)) {
        __typeof__(&compression_decode_buffer) one = (__typeof__(one))hooked((void *)compression_decode_buffer);
        uint8_t packed[64], out[64]; size_t n = compression_encode_buffer(packed, sizeof packed - 1, (const uint8_t *)"hello", 5, NULL, COMPRESSION_BROTLI);
        packed[n] = 0x42;
        static const uint8_t large[] = {0x11, 0x1a, 0x08, 0x00, 0x02, 'h', 'e', 'l', 'l', 'o', 0x03};   // "hello" with a large window
        // same answers as the system: whole input, exact room, too little room, no room, cut off, a byte too many, large window
        struct { const uint8_t *in; size_t size, room, want; } t[] = {
            {packed, n, 64, 5}, {packed, n, 5, 5}, {packed, n, 4, 0}, {packed, n, 0, 0}, {packed, n - 1, 64, 0}, {packed, n + 1, 64, 5}, {large, sizeof large, 64, 0}};
        for (unsigned i = 0; i < sizeof t / sizeof *t; i++)
            CHECK(one(out, t[i].room, t[i].in, t[i].size, NULL, COMPRESSION_BROTLI) == t[i].want && compression_decode_buffer(out, t[i].room, t[i].in, t[i].size, NULL, COMPRESSION_BROTLI) == t[i].want);
    }
    program = "com.apple.WebKit.WebContent";
    CHECK(hisn_fix_BROTLI.install());
    stream_functions apple = {compression_stream_init, compression_stream_process, compression_stream_destroy};
    stream_functions ours = {(__typeof__(apple.init))hooked((void *)compression_stream_init), (__typeof__(apple.process))hooked((void *)compression_stream_process), (__typeof__(apple.destroy))hooked((void *)compression_stream_destroy)};
    __typeof__(&compression_decode_buffer) whole = (__typeof__(whole))hooked((void *)compression_decode_buffer);
    if (!ours.init || !whole) { CHECK(!"the four functions were replaced"); return; }
    NSMutableArray<NSData *> *samples = [NSMutableArray arrayWithObjects:[@"a" dataUsingEncoding:NSUTF8StringEncoding], [NSData dataWithContentsOfFile:@"../../db/hisn-db.json"], [NSData dataWithContentsOfFile:@"../../README.md"], [NSMutableData dataWithLength:300000], nil];
    NSMutableData *noise = [NSMutableData dataWithLength:70001];
    arc4random_buf(noise.mutableBytes, noise.length);
    [samples addObject:noise];
    compression_algorithm kinds[] = {COMPRESSION_BROTLI, COMPRESSION_ZLIB, COMPRESSION_LZFSE};
    for (int k = 0; k < 3; k++) for (NSData *d in samples) @autoreleasepool {
        NSMutableData *p = [NSMutableData dataWithLength:d.length + 4096];
        p.length = compression_encode_buffer(p.mutableBytes, p.length, d.bytes, d.length, NULL, kinds[k]);
        CHECK(p.length);
        compression_status a, b;
        for (NSNumber *in in @[@7, @4096, @1000000]) for (NSNumber *out in @[@513, @65536]) {
            if (in.intValue == 7 && p.length > 100000) continue;
            NSData *x = unpack(apple, p, kinds[k], in.unsignedLongValue, out.unsignedLongValue, &a), *y = unpack(ours, p, kinds[k], in.unsignedLongValue, out.unsignedLongValue, &b);
            CHECK([x isEqual:d] && [y isEqual:d] && a == COMPRESSION_STATUS_END && b == a);
        }
        NSMutableData *o = [NSMutableData dataWithLength:d.length];
        CHECK(whole(o.mutableBytes, o.length, p.bytes, p.length, NULL, kinds[k]) == d.length && [o isEqual:d]);
        // a download that stops half-way: the part that arrived, and no success
        NSData *half = [p subdataWithRange:NSMakeRange(0, p.length / 2)];
        NSData *y = unpack(ours, half, kinds[k], 4096, 65536, &b);
        if (kinds[k] == COMPRESSION_BROTLI) {
            CHECK(b != COMPRESSION_STATUS_END && y.length <= d.length && [y isEqual:[d subdataWithRange:NSMakeRange(0, y.length)]]);
            for (NSNumber *cut in @[@0, @1, @(p.length / 3), @(p.length - 1)]) for (NSNumber *in in @[@1, @4096]) for (NSNumber *room in @[@600, @65536]) {
                if (in.intValue == 1 && cut.intValue > 50000) continue;
                NSData *part = [p subdataWithRange:NSMakeRange(0, cut.unsignedLongValue)];
                size_t turns[2] = {0};
                compression_status end[2];
                NSData *got[2];
                for (int w = 0; w < 2; w++) got[w] = until_not_ok(w ? ours : apple, part, in.unsignedLongValue, room.unsignedLongValue, &turns[w], &end[w]);
                CHECK(end[0] == end[1] && end[1] == COMPRESSION_STATUS_ERROR && turns[1] <= turns[0] + 1 && [got[0] isEqual:got[1]]);
            }
        }
    }
    // a stream that was opened before the fix came stays with the system to its end
    compression_stream s;
    CHECK(apple.init(&s, COMPRESSION_STREAM_DECODE, COMPRESSION_BROTLI) == COMPRESSION_STATUS_OK);
    uint8_t small[64]; size_t n = compression_encode_buffer(small, sizeof small, (const uint8_t *)"hello", 5, NULL, COMPRESSION_BROTLI); char out[16] = "";
    s.src_ptr = small; s.src_size = n; s.dst_ptr = (uint8_t *)out; s.dst_size = sizeof out;
    CHECK(ours.process(&s, COMPRESSION_STREAM_FINALIZE) == COMPRESSION_STATUS_END && !memcmp(out, "hello", 5) && ours.destroy(&s) == COMPRESSION_STATUS_OK);
    // packing is not touched
    CHECK(ours.init(&s, COMPRESSION_STREAM_ENCODE, COMPRESSION_BROTLI) == COMPRESSION_STATUS_OK && ours.destroy(&s) == COMPRESSION_STATUS_OK);
    CHECK(!refused[HISN_FIX_BROTLI]);
}

int main(void) { @autoreleasepool {
    test_list();
    test_usb();
    test_resend();
    test_model();
    test_glyph();
    test_web();
    test_symbols();
    test_backup();
    test_brotli();
    printf("fixes: %d checks, %d failures\n", checks, failures);
    return failures != 0;
} }
