#import "HUtil.h"
#import "HRemote.h"
#import <CommonCrypto/CommonDigest.h>
#import <fcntl.h>
#import <fts.h>
#import <glob.h>
#import <sys/stat.h>
#import <unistd.h>

extern bool _dyld_shared_cache_contains_path(const char *path);

enum { MAX_FILES = 4000, MAX_DEPTH = 6 };
static const off_t kMaxFile = 32 << 20, kMaxTotal = 512 << 20;

static NSArray<NSString *> *strings(NSDictionary *ioc, NSString *key) {
    NSMutableArray *out = [NSMutableArray array];
    id list = ioc[key];
    if (![list isKindOfClass:NSArray.class]) return out;
    for (id e in list) {
        id v = [e isKindOfClass:NSDictionary.class] ? (e[@"v"] ?: e[@"name"]) : e;
        // "legit" names belong to iOS too, so a match alone means nothing.
        if ([e isKindOfClass:NSDictionary.class] && [e[@"legit"] respondsToSelector:@selector(boolValue)] && [e[@"legit"] boolValue]) continue;
        if ([v isKindOfClass:NSString.class] && [v length]) [out addObject:v];
    }
    return out;
}
static void add(NSMutableArray *f, NSString *kind, NSString *subject, NSString *reason) {
    [f addObject:@{@"kind": kind, @"subject": subject, @"reason": reason}];
}
static NSString *canonical(NSString *p) {
    return [p hasPrefix:@"/var/"] || [p hasPrefix:@"/tmp/"] ? [@"/private" stringByAppendingString:p] : p;
}

static void scanPaths(NSDictionary *ioc, NSMutableArray *found) {
    for (NSString *raw in strings(ioc, @"paths")) {
        // "<uuid>" style placeholders in published paths mean "any text".
        NSString *p = [raw stringByReplacingOccurrencesOfString:@"<[^>/]*>" withString:@"*" options:NSRegularExpressionSearch range:NSMakeRange(0, raw.length)];
        if (![p hasPrefix:@"/"]) continue;
        struct stat st;
        if ([p rangeOfCharacterFromSet:[NSCharacterSet characterSetWithCharactersInString:@"*?["]].location == NSNotFound) {
            if (!lstat(p.fileSystemRepresentation, &st)) add(found, @"path", p, @"This path is on the list of published attack traces.");
            continue;
        }
        glob_t g = {0};
        if (!glob(p.fileSystemRepresentation, GLOB_NOSORT, NULL, &g))
            for (size_t i = 0; i < (size_t)g.gl_pathc && i < 50; i++)
                add(found, @"path", @(g.gl_pathv[i]) ?: p, [NSString stringWithFormat:@"Matches the published attack trace %@.", p]);
        globfree(&g);
    }
}

static BOOL hashFile(const char *path, NSString **hex) {
    int fd = open(path, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC);
    if (fd < 0) return NO;
    struct stat st;
    if (fstat(fd, &st) || !S_ISREG(st.st_mode)) { close(fd); return NO; }
    CC_SHA256_CTX c; CC_SHA256_Init(&c);
    static unsigned char buf[1 << 16];
    ssize_t n; off_t total = 0;
    while ((n = read(fd, buf, sizeof buf)) > 0 && (total += n) <= kMaxFile) CC_SHA256_Update(&c, buf, (CC_LONG)n);
    close(fd);
    if (n != 0) return NO;
    unsigned char md[CC_SHA256_DIGEST_LENGTH]; CC_SHA256_Final(md, &c);
    NSMutableString *s = [NSMutableString string];
    for (size_t i = 0; i < sizeof md; i++) [s appendFormat:@"%02x", md[i]];
    *hex = s;
    return YES;
}

static NSDictionary *scanHashes(NSDictionary *ioc, NSMutableArray *found) {
    NSMutableDictionary *bad = [NSMutableDictionary dictionary];
    if ([ioc[@"sha256"] isKindOfClass:NSArray.class])
        for (id e in ioc[@"sha256"]) {
            BOOL d = [e isKindOfClass:NSDictionary.class];
            id h = d ? e[@"hash"] : e, n = d ? e[@"name"] : nil;
            if ([h isKindOfClass:NSString.class]) bad[[h lowercaseString]] = [n isKindOfClass:NSString.class] ? n : @"unnamed sample";
        }
    NSMutableOrderedSet *roots = [NSMutableOrderedSet orderedSet];
    for (NSString *r in @[@"/private/var/tmp", @"/tmp", @"/private/var/mobile/Library/Caches"]) {
        NSString *real = HRealPath(r);
        if (real) [roots addObject:real];
    }
    NSUInteger hashed = 0, skipped = 0; off_t total = 0; BOOL limited = NO;
    for (NSString *root in roots) {
        if (!bad.count) break;
        char *argv[] = {(char *)root.fileSystemRepresentation, NULL};
        FTS *t = fts_open(argv, FTS_PHYSICAL | FTS_NOCHDIR | FTS_XDEV, NULL);
        if (!t) continue;
        for (FTSENT *f; (f = fts_read(t));) {
            if (f->fts_info == FTS_D && f->fts_level >= MAX_DEPTH) { fts_set(t, f, FTS_SKIP); limited = YES; continue; }
            if (f->fts_info != FTS_F) continue;
            if (hashed >= MAX_FILES || total >= kMaxTotal) { limited = YES; break; }
            if (f->fts_statp->st_size > kMaxFile) { skipped++; continue; }
            @autoreleasepool {
                NSString *hex;
                if (!hashFile(f->fts_path, &hex)) { skipped++; continue; }
                hashed++; total += f->fts_statp->st_size;
                if (bad[hex]) add(found, @"file_hash", @(f->fts_path) ?: @"?", [NSString stringWithFormat:@"The file is identical to a published malicious sample (%@).", bad[hex]]);
            }
        }
        fts_close(t);
    }
    return @{@"files_hashed": @(hashed), @"files_skipped": @(skipped), @"limit_reached": @(limited)};
}

static BOOL onSystemVolume(NSString *p) {
    for (NSString *d in @[@"/System", @"/usr", @"/bin", @"/sbin", @"/Applications", @"/Library", @"/private/preboot/Cryptexes"])
        if (HPathInside(p, d)) return YES;
    return NO;
}

NSDictionary *HScan(NSString **error) {
    NSString *jb = HJBRoot();
    NSDictionary *ioc = HReadJSON(H_IOC, error);
    if (!ioc) return nil;
    // Without them the search would find nothing and call that clean.
    if (!strings(ioc, @"paths").count || ![ioc[@"sha256"] isKindOfClass:NSArray.class] || ![ioc[@"sha256"] count]) { if (error) *error = @"it has no paths or no hashes"; return nil; }
    NSMutableArray *found = [NSMutableArray array], *notes = [NSMutableArray array];
    if (!jb) HNote(notes, @"jailbreak_root_unknown", @"", @"/var/jb could not be resolved, so jailbreak files may be reported below.");
    scanPaths(ioc, found);
    NSDictionary *hashes = scanHashes(ioc, found);
    if ([hashes[@"limit_reached"] boolValue]) HNote(notes, @"limit", @"", @"Folder scan stopped at its size, count or depth limit; some files were not checked.");

    NSDictionary *procs = HProcesses();
    if (!procs.count) HNote(notes, @"process_list_unreadable", @"", @"The process list could not be read; processes were not checked.");
    NSSet *badNames = [NSSet setWithArray:strings(ioc, @"processes")];
    NSArray *targets = @[@"powerd", @"SpringBoard", @"imagent", @"mediaplaybackd", @"locationd", @"configd", @"assistd"];
    NSMutableDictionary *checked = [NSMutableDictionary dictionary];
    for (NSNumber *pid in [procs.allKeys sortedArrayUsingSelector:@selector(compare:)]) @autoreleasepool {
        NSString *path = canonical(procs[pid]), *name = path.lastPathComponent;
        NSString *subject = [NSString stringWithFormat:@"%@ (pid %@)", path, pid];
        BOOL ours = jb && HPathInside(path, jb), sys = onSystemVolume(path);
        if ([badNames containsObject:name] && !sys && !ours)
            add(found, @"process_name", subject, @"A running process has the name of a published malicious process and is not part of iOS.");
        if (HPathInside(path, @"/private/var") && !HPathInside(path, @"/private/var/containers/Bundle") && !ours)
            add(found, @"process_path", subject, @"A program is running from a data folder where iOS does not keep programs. Some developer tools do this too.");
        if (!sys || ![targets containsObject:name]) continue;
        NSUInteger unreadable = 0;
        task_t task = HRemoteOpen(pid.intValue);
        NSArray *images = [HRemoteImages(task, &unreadable) valueForKey:@"path"];
        HRemoteClose(task);
        if (!images) { HNote(notes, @"not_inspected", name, [NSString stringWithFormat:@"%@ (pid %@) could not be inspected.", name, pid]); continue; }
        checked[name] = @([checked[name] unsignedIntegerValue] + images.count);
        if (unreadable) HNote(notes, @"image_names_unreadable", name, [NSString stringWithFormat:@"%lu image names in %@ could not be read.", (unsigned long)unreadable, name]);
        for (NSString *img in images) {
            if (_dyld_shared_cache_contains_path(img.fileSystemRepresentation)) continue;
            NSString *real = HRealPath(img), *c = real ?: canonical(img);
            if (onSystemVolume(c) || (jb && HPathInside(c, jb))) continue;
            add(found, @"loaded_image", [NSString stringWithFormat:@"%@ in %@ (pid %@)", img, name, pid],
                real ? @"Code from outside iOS and the jailbreak folder is loaded in a system process."
                     : @"Code is loaded in a system process, but its file no longer exists on disk.");
        }
    }
    for (NSString *t in targets) if (!checked[t] && procs.count && ![[procs.allValues valueForKey:@"lastPathComponent"] containsObject:t]) HNote(notes, @"not_running", t, [t stringByAppendingString:@" is not running now, so it was not inspected."]);
    if (strings(ioc, @"domains").count || strings(ioc, @"strings").count)
        HNote(notes, @"markers_not_searched", @"", @"Published domains and text markers are not searched for by this scan.");
    NSDictionary *device = HDeviceFacts(notes);
    id sha = ioc[@"sha256"];
    return @{@"clean": found.count ? @NO : @YES, @"findings": found, @"notes": [notes valueForKey:@"text"], @"note_items": HNoteItems(notes), @"files": hashes,
             @"checks": @{@"paths": @(strings(ioc, @"paths").count), @"hashes": @([sha isKindOfClass:NSArray.class] ? [sha count] : 0), @"process_names": @(badNames.count)},
             @"processes_checked": @(procs.count), @"images_checked": checked, @"device": device};
}

static void printDevice(NSDictionary *d) {
    NSDictionary *log = d[@"shutdown_log"], *lock = d[@"lock_screen"];
    HOut(@"\nAbout this phone:\n  Running for %@ day(s) without a restart. Some spyware does not survive a restart.", d[@"uptime_days"]);
    for (NSDictionary *p in d[@"profiles"])
        HOut(@"  Profile \"%@\"%@", p[@"name"], [p[@"kind"] isEqual:@"mdm"] ? @": can manage this phone from afar" : [p[@"kind"] isEqual:@"root_certificate"] ? @": adds a root certificate" : @"");
    if ([d[@"root_certificates"] integerValue]) HOut(@"  %@ root certificate(s) were added to those of iOS. Their owners could read encrypted traffic.", d[@"root_certificates"]);
    if ([log[@"checked"] boolValue]) HOut(@"  Shutdown log: %@ entries, %lu suspicious.", log[@"entries"], (unsigned long)[log[@"suspicious"] count]);
    if ([log[@"developer"] integerValue]) HOut(@"    %@ from Apple's developer tools (Xcode); normal if this phone was used for development.", log[@"developer"]);
    for (NSString *p in log[@"suspicious"]) HOut(@"    suspicious: %@", p);
    NSMutableArray *reach = [NSMutableArray array];
    for (NSArray *k in @[@[@"siri", @"Siri"], @[@"today", @"Today View"], @[@"notifications", @"notifications"], @[@"control_center", @"Control Center"]])
        if ([lock[k[0]] boolValue]) [reach addObject:k[1]];
    if (lock) HOut(@"  Usable while locked: %@.", reach.count ? [reach componentsJoinedByString:@", "] : @"nothing of Siri, Today View, notifications and Control Center");
}

int HCmdScan(BOOL json) {
    if (!HNeedRoot()) return H_FAIL;
    NSString *e = nil;
    NSDictionary *r = HScan(&e);
    if (!r) { HErr(@"cannot load the trace list: %@", e); return H_FAIL; }
    NSArray *found = r[@"findings"];
    // "clean" is about published traces only; the shutdown log has its own list.
    int rc = found.count || [r[@"device"][@"shutdown_log"][@"suspicious"] count] ? H_FINDINGS : H_OK;
    if (json) { HPrintJSON(r); return rc; }
    HOut(@"Checked %@ known paths, %@ files, %@ processes, and loaded code in %lu system processes.",
         r[@"checks"][@"paths"], r[@"files"][@"files_hashed"], r[@"processes_checked"], (unsigned long)[r[@"images_checked"] count]);
    if (!found.count) HOut(@"No known traces were found. This does not prove that the device was never attacked.");
    else HOut(@"%lu item(s) deserve a look. A match is a reason to check, not proof of an attack:", (unsigned long)found.count);
    for (NSDictionary *f in found) HOut(@"\n- %@\n  %@", HPlain(f[@"subject"]), f[@"reason"]);
    printDevice(r[@"device"]);
    if ([r[@"notes"] count]) HOut(@"\nNotes:");
    for (NSString *n in r[@"notes"]) HOut(@"  %@", HPlain(n));
    return rc;
}
