#import "HUtil.h"
#import <fcntl.h>
#import <sqlite3.h>
#import <sys/stat.h>
#import <unistd.h>

// Facts about the device that `scan` shows next to its findings. All read-only, and none of them proves an attack.
#define PROFILES  @"/var/containers/Shared/SystemGroup/systemgroup.com.apple.configurationprofiles/Library/ConfigurationProfiles"
#define USERCONF  @"/var/mobile/Library/UserConfigurationProfiles"
#define TRUST     @"/private/var/protected/trustd/private/TrustStore.sqlite3"
#define SHUTDOWN  @"/private/var/db/diagnostics/shutdown.log"
enum { MAX_PROFILES = 100, MAX_LOG = 4 << 20, MAX_SUSPICIOUS = 20 };

static NSDictionary *plistAt(NSString *path) {
    NSData *d = HReadFile(path, 1 << 20, NULL);
    id p = d ? [NSPropertyListSerialization propertyListWithData:d options:0 format:NULL error:NULL] : nil;
    return [p isKindOfClass:NSDictionary.class] ? p : nil;
}
static NSString *text(id v) { return [v isKindOfClass:NSString.class] && [v length] ? v : nil; }
static BOOL hasPayload(id profile, NSString *type) {
    id list = [profile isKindOfClass:NSDictionary.class] ? profile[@"PayloadContent"] : nil;
    if (![list isKindOfClass:NSArray.class]) return NO;
    for (id p in list) if ([p isKindOfClass:NSDictionary.class] && [p[@"PayloadType"] isEqual:type]) return YES;
    return NO;
}

// Installed configuration profiles. Whoever installs one can read traffic (root certificate) or manage the device (mdm).
static NSArray *profiles(NSMutableArray *notes) {
    NSArray *names = [NSFileManager.defaultManager contentsOfDirectoryAtPath:PROFILES error:NULL];
    if (!names) HNote(notes, @"profiles_unreadable", @"", @"The list of installed profiles could not be read.");
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *f in [names sortedArrayUsingSelector:@selector(compare:)]) @autoreleasepool {
        if (![f hasPrefix:@"profile-"] || ![f hasSuffix:@".stub"] || out.count >= MAX_PROFILES) continue;
        NSDictionary *p = plistAt([PROFILES stringByAppendingPathComponent:f]);
        id inner = p[@"OTAProfileStub"];
        BOOL mdm = hasPayload(p, @"com.apple.mdm") || hasPayload(inner, @"com.apple.mdm"), root = hasPayload(p, @"com.apple.security.root") || hasPayload(inner, @"com.apple.security.root");
        [out addObject:@{@"name": HPlain(text(p[@"PayloadDisplayName"]) ?: text(p[@"PayloadIdentifier"]) ?: f), @"kind": mdm ? @"mdm" : root ? @"root_certificate" : @"profile"}];
    }
    return out;
}

// How many root certificates were added by hand or by a profile; nil when that cannot be told.
static NSNumber *rootCertificates(void) {
    struct stat st;
    if (!stat([TRUST stringByAppendingString:@"-wal"].fileSystemRepresentation, &st) && st.st_size) return nil; // not all in the main file
    sqlite3 *db = NULL; sqlite3_stmt *q = NULL; NSNumber *n = nil;
    NSString *uri = [NSString stringWithFormat:@"file:%@?immutable=1", TRUST]; // immutable: no lock and no extra files
    if (sqlite3_open_v2(uri.UTF8String, &db, SQLITE_OPEN_READONLY | SQLITE_OPEN_URI, NULL) == SQLITE_OK &&
        sqlite3_prepare_v2(db, "SELECT count(*) FROM tsettings", -1, &q, NULL) == SQLITE_OK && sqlite3_step(q) == SQLITE_ROW) n = @(sqlite3_column_int(q, 0));
    sqlite3_finalize(q);
    sqlite3_close(db);
    return n;
}

// iOS writes down which programs were still running when it shut down. Programs in these two folders are a published
// trace of spyware (Kaspersky, iShutdown). Newer iOS versions empty the file at every start, so no entry proves nothing.
// Xcode's Instruments run from a subfolder of the same place under Apple's own names, so those are only counted. The log
// has names, not signatures: someone who knows this could hide behind such a name.
static NSDictionary *shutdownLog(void) {
    NSMutableOrderedSet *odd = [NSMutableOrderedSet orderedSet];
    NSUInteger entries = 0, developer = 0;
    struct stat st;
    int fd = open(SHUTDOWN.fileSystemRepresentation, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC);
    BOOL ok = fd >= 0 && !fstat(fd, &st) && S_ISREG(st.st_mode);
    if (ok) @autoreleasepool {
        NSMutableData *d = [NSMutableData dataWithLength:(NSUInteger)MIN(st.st_size, (off_t)MAX_LOG)]; // the newest part
        ssize_t n = pread(fd, d.mutableBytes, d.length, st.st_size - (off_t)d.length);
        ok = n >= 0;
        d.length = ok ? (NSUInteger)n : 0;
        NSString *t = [[NSString alloc] initWithData:d encoding:NSISOLatin1StringEncoding];
        for (NSString *line in [t componentsSeparatedByString:@"\n"]) {
            if (![line containsString:@"remaining client pid"]) continue;
            entries++;
            NSRange a = [line rangeOfString:@"("], z = [line rangeOfString:@")" options:NSBackwardsSearch];
            if (a.location == NSNotFound || z.location == NSNotFound || z.location <= a.location) continue;
            NSString *p = [line substringWithRange:NSMakeRange(a.location + 1, z.location - a.location - 1)];
            if ([p hasPrefix:@"/var/"]) p = [@"/private" stringByAppendingString:p];
            if ([p hasPrefix:@"/private/var/db/com.apple.xpc.roleaccountd.staging/exec/com.apple.dt."]) { developer++; continue; }
            if (([p hasPrefix:@"/private/var/db/"] || [p hasPrefix:@"/private/var/tmp/"]) && odd.count < MAX_SUSPICIOUS) [odd addObject:HPlain(p)];
        }
    }
    if (fd >= 0) close(fd);
    return @{@"checked": ok ? @YES : @NO, @"entries": @(entries), @"developer": @(developer), @"suspicious": odd.array};
}

// What can be used while the device is locked. nil when iOS keeps the settings elsewhere.
static NSDictionary *lockScreen(void) {
    NSDictionary *keys = @{@"siri": @"allowAssistantWhileLocked", @"today": @"allowLockScreenTodayView",
                           @"notifications": @"allowLockScreenNotificationsView", @"control_center": @"allowLockScreenControlCenter"};
    for (NSString *dir in @[USERCONF, PROFILES]) {
        id all = plistAt([dir stringByAppendingPathComponent:@"EffectiveUserSettings.plist"])[@"restrictedBool"];
        NSMutableDictionary *out = [NSMutableDictionary dictionary];
        for (NSString *k in keys) {
            id e = [all isKindOfClass:NSDictionary.class] ? all[keys[k]] : nil, v = [e isKindOfClass:NSDictionary.class] ? e[@"value"] : nil;
            if ([v isKindOfClass:NSNumber.class]) out[k] = [v boolValue] ? @YES : @NO;
        }
        if (out.count) return out;
    }
    return nil;
}

NSDictionary *HDeviceFacts(NSMutableArray *notes) {
    time_t boot = HBootTime(), now = time(NULL);
    NSMutableDictionary *d = [@{@"uptime_days": @(boot && now > boot ? (now - boot) / 86400 : 0), @"profiles": profiles(notes), @"shutdown_log": shutdownLog()} mutableCopy];
    NSNumber *roots = rootCertificates();
    if (roots) d[@"root_certificates"] = roots;
    else HNote(notes, @"root_certificates_unreadable", @"", @"Added root certificates could not be counted.");
    if (![d[@"shutdown_log"][@"checked"] boolValue]) HNote(notes, @"shutdown_log_unreadable", @"", @"The shutdown log could not be read.");
    d[@"lock_screen"] = lockScreen();
    return d;
}
