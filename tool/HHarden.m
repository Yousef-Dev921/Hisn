#import "HUtil.h"
#import <CommonCrypto/CommonDigest.h>
#import <fcntl.h>
#import <fts.h>
#import <glob.h>
#import <sys/stat.h>
#import <unistd.h>

static NSArray<NSString *> *scopeDirs(void) {
    return @[@"usr/lib/TweakInject", @"Library/LaunchDaemons", @"usr/libexec", @"Library/PreferenceBundles"];
}

static NSString *const kReplaced = @"was replaced since; left alone", *const kModified = @"differs from what its package installed; reinstall that package";

// Opens exactly the object that was examined (a link itself, not its target). All later changes go through
// this descriptor, so swapping the path in between has no effect. NULL reason on success.
static int openSame(NSString *path, BOOL link, int64_t born, uint64_t ino, NSString **why) {
    int fd = open(path.fileSystemRepresentation, O_RDONLY | O_NONBLOCK | O_CLOEXEC | (link ? O_SYMLINK : O_NOFOLLOW));
    if (fd < 0) { *why = errno == ELOOP ? kReplaced : @(strerror(errno)); return -1; }
    struct stat st; char real[PATH_MAX];
    if (fstat(fd, &st) || fcntl(fd, F_GETPATH, real)) *why = @(strerror(errno));
    else if ((born && st.st_birthtimespec.tv_sec != born) || (uint64_t)st.st_ino != ino || (link ? !S_ISLNK(st.st_mode) : !S_ISREG(st.st_mode) && !S_ISDIR(st.st_mode)))
        *why = kReplaced;
    else if (!S_ISDIR(st.st_mode) && st.st_nlink != 1) *why = @"has several hard links; left alone";
    else if (!HPathInside(@(real), HJBRoot())) *why = @"is outside the jailbreak folder; left alone";
    else return fd;
    close(fd);
    return -1;
}

// Does the file still have the MD5 sum of dpkg's list? `sum` holds one, or several separated by spaces when several
// packages list the file. An empty sum is not known and says yes.
static BOOL hasSum(int fd, NSString *sum) {
    if (!sum.length) return YES;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations" // dpkg knows no better sum
    CC_MD5_CTX c; CC_MD5_Init(&c);
    unsigned char md[CC_MD5_DIGEST_LENGTH];
    static unsigned char buf[1 << 16];
    ssize_t n; off_t at = 0;
    while ((n = pread(fd, buf, sizeof buf, at)) > 0 && (at += n) <= 256 << 20) CC_MD5_Update(&c, buf, (CC_LONG)n);
    CC_MD5_Final(md, &c);
#pragma clang diagnostic pop
    NSMutableString *s = [NSMutableString string];
    for (size_t i = 0; i < sizeof md; i++) [s appendFormat:@"%02x", md[i]];
    return !n && [[sum componentsSeparatedByString:@" "] containsObject:s];
}

// Files, links and folders that dpkg installed, relative to the jailbreak folder, with the MD5 sum if dpkg has one. dpkg
// itself is not run.
static NSDictionary<NSString *, NSString *> *packagedPaths(NSMutableArray *notes) {
    NSMutableDictionary *out = [NSMutableDictionary dictionary];
    NSString *jb = HJBRoot(), *dir = HRealPath(@"/var/jb/Library/dpkg/info");
    struct stat st;
    if (!dir || !HPathInside(dir, jb) || lstat(dir.fileSystemRepresentation, &st) || st.st_uid != H_TRUSTED_UID || (st.st_mode & 022)) {
        HNote(notes, @"package_list_missing", @"", @"The list of installed packages is missing or not protected, so nothing can be changed automatically.");
        return out;
    }
    NSMutableDictionary *parents = [NSMutableDictionary dictionary]; // tweaks are listed under a linked folder
    for (NSString *f in [NSFileManager.defaultManager contentsOfDirectoryAtPath:dir error:NULL]) @autoreleasepool {
        BOOL sums = [f hasSuffix:@".md5sums"]; // "<32 digits>  var/jb/..."
        if (!sums && ![f hasSuffix:@".list"]) continue;
        NSData *d = HReadTrusted([dir stringByAppendingPathComponent:f], 16 << 20);
        NSString *t = d ? [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding] : nil;
        for (NSString *l in [t componentsSeparatedByString:@"\n"]) {
            if (sums && l.length < 35) continue;
            NSString *line = sums ? [@"/" stringByAppendingString:[l substringFromIndex:34]] : l;
            if (![line hasPrefix:@"/var/jb/"] || [line.pathComponents containsObject:@".."]) continue;
            NSString *parent = line.stringByDeletingLastPathComponent;
            NSString *real = parents[parent] ?: (parents[parent] = HRealPath(parent) ?: @"");
            if (!HPathInside(real, jb)) continue;
            NSString *rel = [[real stringByAppendingPathComponent:line.lastPathComponent] substringFromIndex:jb.length + 1];
            NSString *known = out[rel], *sum = sums ? [l substringToIndex:32] : @""; // a file may have moved to another package
            out[rel] = known.length && sum.length ? [NSString stringWithFormat:@"%@ %@", known, sum] : known.length ? known : sum;
        }
    }
    return out;
}

// How an item is weak, or why it is left alone: a code for --json, and here its text for the terminal.
static NSString *wording(NSString *code) {
    return @{@"owner": @"not owned by root", @"writable": @"writable by users other than root", @"owner_writable": @"not owned by root and writable by other users",
             @"privileged_owner": @"runs with high privileges, so its owner is never changed; check where it came from",
             @"launch_file_writable": @"others could have changed this launch file; check it first",
             @"hard_links": @"has several hard links",
             @"special_file": @"not a regular file or folder",
             @"setuid_other_owner": @"setuid/setgid file with another owner; changing the owner to root would raise its privileges",
             @"private_to_owner": @"private to its owner; changing the owner could break the tweak",
             @"modified": kModified,
             @"not_packaged": @"not part of an installed package"}[code ?: @""] ?: @"";
}

// Taking ownership, or removing write bits that make launchd refuse a file, would turn a planted file into a trusted one.
static NSString *privilegedReason(NSString *scope, const struct stat *st) {
    BOOL daemons = [scope isEqual:@"Library/LaunchDaemons"];
    if (!daemons && ![scope isEqual:@"usr/libexec"]) return nil;
    if (st->st_uid) return @"privileged_owner";
    return daemons && !S_ISDIR(st->st_mode) ? @"launch_file_writable" : nil;
}

static NSString *skipReason(const struct stat *st) {
    mode_t m = st->st_mode;
    if (S_ISLNK(m)) return st->st_nlink > 1 ? @"hard_links" : nil;
    if (!S_ISREG(m) && !S_ISDIR(m)) return @"special_file";
    if (m & (S_ISUID | S_ISGID) && (st->st_uid || (S_ISREG(m) && m & S_ISGID && st->st_gid))) return @"setuid_other_owner";
    if (S_ISREG(m) && st->st_nlink > 1) return @"hard_links";
    if (st->st_uid && (m & 0400) && !(m & 0004)) return @"private_to_owner";
    return nil;
}

static NSArray *findWeak(NSMutableArray *notes) {
    NSMutableArray *out = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    NSString *jb = HJBRoot();
    NSDictionary *packaged = packagedPaths(notes);
    for (NSString *rel in scopeDirs()) {
        NSString *root = HRealPath([@"/var/jb" stringByAppendingPathComponent:rel]);
        if (!root || [seen containsObject:root]) continue;
        if (!HPathInside(root, jb)) { HNote(notes, @"scope_outside", rel, [NSString stringWithFormat:@"%@ points outside the jailbreak folder and was skipped.", rel]); continue; }
        [seen addObject:root];
        // Parent folders are only reported: changing them is outside this command's scope.
        for (NSString *d = root.stringByDeletingLastPathComponent; HPathInside(d, jb) && ![seen containsObject:d]; d = d.stringByDeletingLastPathComponent) {
            [seen addObject:d];
            struct stat st;
            if (!lstat(d.fileSystemRepresentation, &st) && (st.st_uid || st.st_mode & 022))
                HNote(notes, @"parent_writable", d, [NSString stringWithFormat:@"Parent folder %@ is writable by users other than root (uid %u, mode %03o). Not changed automatically.", d, st.st_uid, st.st_mode & 0777]);
        }
        char *argv[] = {(char *)root.fileSystemRepresentation, NULL};
        FTS *t = fts_open(argv, FTS_PHYSICAL | FTS_NOCHDIR | FTS_XDEV, NULL);
        if (!t) { HNote(notes, @"unreadable", root, [root stringByAppendingString:@" could not be read."]); continue; }
        for (FTSENT *f; (f = fts_read(t));) @autoreleasepool {
            if (f->fts_info == FTS_DP) continue;
            if (f->fts_info == FTS_ERR || f->fts_info == FTS_DNR || f->fts_info == FTS_NS) {
                NSString *bad = @(f->fts_path) ?: @"?";
                HNote(notes, @"unreadable", bad, [bad stringByAppendingString:@" could not be read."]);
                continue;
            }
            const struct stat *st = f->fts_statp;
            BOOL link = S_ISLNK(st->st_mode), owner = st->st_uid != 0, writable = !link && (st->st_mode & 022);
            NSString *p = @(f->fts_path);
            if (!p || (!owner && !writable)) continue;
            NSString *why = owner && writable ? @"owner_writable" : owner ? @"owner" : @"writable";
            NSMutableDictionary *d = [@{@"path": [p substringFromIndex:jb.length + 1], @"uid": @(st->st_uid), @"gid": @(st->st_gid),
                                        @"mode": @(st->st_mode & 07777), @"link": @(link), @"dev": @(st->st_dev), @"ino": @(st->st_ino), @"born": @(st->st_birthtimespec.tv_sec), @"reason": why} mutableCopy];
            d[@"sum"] = S_ISREG(st->st_mode) ? packaged[d[@"path"]] : nil;
            d[@"skip"] = privilegedReason(rel, st) ?: (packaged[d[@"path"]] ? skipReason(st) : @"not_packaged");
            if (!d[@"skip"] && [d[@"sum"] length]) {
                int fd = open(f->fts_path, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC);
                if (fd >= 0 && !hasSum(fd, d[@"sum"])) d[@"skip"] = @"modified"; // others could write to it
                if (fd >= 0) close(fd);
            }
            [out addObject:d];
        }
        fts_close(t);
    }
    return out;
}

// Returns nil on success, otherwise why nothing was changed.
static NSString *setOwner(NSString *path, NSDictionary *item, uid_t u, gid_t g, mode_t mode) {
    BOOL link = [item[@"link"] boolValue];
    if (!item[@"dev"] || !item[@"ino"]) return @"the backup does not identify this file; left alone";
    NSString *why = nil;
    int fd = openSame(path, link, [item[@"born"] longLongValue], [item[@"ino"] unsignedLongLongValue], &why);
    if (fd < 0) return why;
    if (fchown(fd, u, g) || (!link && fchmod(fd, mode))) why = @(strerror(errno)); // mode last: chown clears setuid bits
    else if (!hasSum(fd, item[@"sum"])) { // checked again now that no other user can open it for writing
        why = kModified;
        if (fchown(fd, [item[@"uid"] unsignedIntValue], [item[@"gid"] unsignedIntValue]) || fchmod(fd, (mode_t)[item[@"mode"] unsignedIntValue])) why = @(strerror(errno));
    }
    close(fd);
    return why;
}

static BOOL sameObject(NSDictionary *a, NSDictionary *b) { return [a[@"born"] isEqual:b[@"born"]] && [a[@"ino"] isEqual:b[@"ino"]]; }

// The files that `--fix` changed: path -> how they were. nil when the backup exists but cannot be read.
static NSDictionary *backup(NSString **error) {
    struct stat st;
    if (lstat(H_PERMS.fileSystemRepresentation, &st) && errno == ENOENT) return @{};
    NSData *d = HReadFile(H_PERMS, 64 << 20, error); // thousands of files: several MB
    id p = d ? [NSPropertyListSerialization propertyListWithData:d options:0 format:NULL error:NULL] : nil, items = [p isKindOfClass:NSDictionary.class] ? p[@"items"] : nil;
    if ([items isKindOfClass:NSDictionary.class]) return items;
    if (d) *error = [H_PERMS stringByAppendingString:@" is damaged. It holds the original owners; move it away only if you do not need them"];
    return nil;
}

static int fix(NSArray *weak, NSMutableArray *changed, NSMutableArray *failed) {
    NSString *e = nil;
    NSMutableDictionary *items = [backup(&e) mutableCopy];
    if (!items) { HErr(@"nothing was changed: %@", e); return H_FAIL; }
    for (NSDictionary *w in weak) {
        // Keep the first record of the same file; a replaced file needs a new one.
        if (w[@"skip"] || sameObject(items[w[@"path"]], w)) continue;
        items[w[@"path"]] = [w dictionaryWithValuesForKeys:@[@"uid", @"gid", @"mode", @"link", @"dev", @"ino", @"born"]];
    }
    // The backup must be on disk, and readable, before anything changes.
    if (!HWritePlist(H_PERMS, @{@"version": @2, @"items": items}, &e) || ![backup(&e) isEqual:items]) { HErr(@"nothing was changed: %@", e ?: @"the backup could not be read back"); return H_FAIL; }
    for (NSDictionary *w in weak) { // parents first
        if (w[@"skip"]) continue;
        NSString *why = setOwner([HJBRoot() stringByAppendingPathComponent:w[@"path"]], w, 0, 0, (mode_t)([w[@"mode"] unsignedIntValue] & ~022u));
        [why ? failed : changed addObject:why ? [NSString stringWithFormat:@"%@: %@", w[@"path"], why] : w[@"path"]];
    }
    return failed.count ? H_FAIL : H_OK;
}

static int undo(BOOL json) {
    NSString *e = nil;
    NSDictionary *items = backup(&e);
    if (!items) { HErr(@"nothing was restored: %@", e); return H_FAIL; }
    if (!items.count) { json ? HPrintJSON(@{@"restored": @[], @"failed": @[]}) : HOut(@"There is nothing to restore."); return H_OK; }
    NSMutableDictionary *left = [NSMutableDictionary dictionary];
    NSMutableArray *restored = [NSMutableArray array], *failed = [NSMutableArray array];
    for (NSString *rel in [[items.allKeys sortedArrayUsingSelector:@selector(compare:)] reverseObjectEnumerator]) { // children before parents
        NSDictionary *i = items[rel];
        BOOL inScope = NO;
        for (NSString *d in scopeDirs()) {
            NSString *r = HRealPath([@"/var/jb" stringByAppendingPathComponent:d]);
            inScope |= r && HPathInside([HJBRoot() stringByAppendingPathComponent:rel], r);
        }
        if (!inScope || [rel.pathComponents containsObject:@".."]) { [failed addObject:[rel stringByAppendingString:@": outside the expected folders"]]; left[rel] = i; continue; }
        NSString *p = [HJBRoot() stringByAppendingPathComponent:rel];
        struct stat st;
        if (lstat(p.fileSystemRepresentation, &st) && errno == ENOENT) continue; // removed since: nothing to restore
        NSString *why = setOwner(p, i, [i[@"uid"] unsignedIntValue], [i[@"gid"] unsignedIntValue], (mode_t)[i[@"mode"] unsignedIntValue]);
        if (!why) [restored addObject:rel];
        else { [failed addObject:[NSString stringWithFormat:@"%@: %@", rel, why]]; if (why != kReplaced) left[rel] = i; } // the old file will not come back
    }
    if (left.count ? !HWritePlist(H_PERMS, @{@"version": @2, @"items": left}, &e) : (unlink(H_PERMS.fileSystemRepresentation) != 0)) HErr(@"could not update the backup: %@", e ?: @(strerror(errno)));
    if (json) HPrintJSON(@{@"restored": restored, @"failed": failed});
    else { HOut(@"Restored %lu item(s).", (unsigned long)restored.count); for (NSString *f in failed) HErr(@"%@", HPlain(f)); }
    return failed.count ? H_FAIL : H_OK;
}

// Collects sshd's settings the way sshd does: the first value wins, "Include" is read in place, and what follows "Match"
// (until the end of that file) holds for some users only.
static void readSSH(NSString *file, BOOL some, int depth, NSMutableDictionary<NSString *, NSString *> *forAll, NSMutableSet<NSString *> *forSome) {
    NSData *d = depth < 8 ? HReadFile(HRealPath(file) ?: file, 1 << 20, NULL) : nil;
    NSString *t = d ? [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding] : nil;
    for (NSString *line in [t componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet]) {
        NSMutableArray<NSString *> *w = [[line componentsSeparatedByCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@" \t=\""]] mutableCopy];
        [w removeObject:@""];
        if (w.count < 2 || [w[0] hasPrefix:@"#"]) continue;
        NSString *key = w[0].lowercaseString, *value = w[1].lowercaseString;
        if ([key isEqual:@"match"]) some = ![value isEqual:@"all"];
        else if ([key isEqual:@"include"]) {
            for (NSString *p in [w subarrayWithRange:NSMakeRange(1, w.count - 1)]) {
                glob_t g = {0};
                if (!glob([p hasPrefix:@"/"] ? p.UTF8String : [@"/var/jb/etc/ssh/" stringByAppendingString:p].UTF8String, 0, NULL, &g))
                    for (size_t i = 0; i < (size_t)g.gl_pathc; i++) readSSH(@(g.gl_pathv[i]) ?: @"", some, depth + 1, forAll, forSome);
                globfree(&g);
            }
        }
        else if (some) [forSome addObject:[NSString stringWithFormat:@"%@ %@", key, value]];
        else if (!forAll[key]) forAll[key] = value;
    }
}

static NSArray *accessRisks(void) {
    NSMutableArray *r = [NSMutableArray array];
    if (!access("/var/jb/usr/sbin/sshd", F_OK)) {
        NSMutableDictionary *all = [NSMutableDictionary dictionary]; NSMutableSet *some = [NSMutableSet set];
        readSSH(@"/var/jb/etc/ssh/sshd_config", NO, 0, all, some);
        NSString *pw = all[@"passwordauthentication"], *asked = all[@"kbdinteractiveauthentication"] ?: all[@"challengeresponseauthentication"]; // new and old name
        // With PAM, sshd also asks for the password as a "keyboard-interactive" question, unless that is off too.
        BOOL pam = [all[@"usepam"] isEqual:@"yes"];
        NSString *how = !pw ? @"the default" : ![pw isEqual:@"no"] ? @"set to yes" : pam && ![asked isEqual:@"no"] ? @"KbdInteractiveAuthentication with UsePAM"
            : [some containsObject:@"passwordauthentication yes"] || (pam && [some containsObject:@"kbdinteractiveauthentication yes"]) ? @"for some users, in a Match block" : nil;
        if (how) [r addObject:@{@"id": @"ssh_password", @"detail": [NSString stringWithFormat:@"SSH accepts passwords (%@). Use keys instead.", how]}];
        if ([all[@"permitrootlogin"] isEqual:@"yes"] || [some containsObject:@"permitrootlogin yes"]) [r addObject:@{@"id": @"ssh_root_login", @"detail": @"SSH allows root to log in directly."}];
    }
    NSData *d = HReadFile(@"/var/jb/etc/master.passwd", 1 << 20, NULL);
    NSString *t = d ? [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding] : nil;
    for (NSString *line in [t componentsSeparatedByString:@"\n"]) {
        NSArray *f = [line componentsSeparatedByString:@":"];
        if (f.count > 1 && [@[@"root", @"mobile"] containsObject:f[0]] && [f[1] isEqual:@"/smx7MYTQIi2M"]) // public default hash
            [r addObject:@{@"id": [@"default_password_" stringByAppendingString:f[0]], @"detail": [NSString stringWithFormat:@"The %@ account still has the well-known default password. Change it with: sudo passwd %@", f[0], f[0]]}];
    }
    NSDictionary *procs = HProcesses();
    for (NSNumber *pid in [procs.allKeys sortedArrayUsingSelector:@selector(compare:)]) {
        NSString *n = [procs[pid] lastPathComponent];
        if ([n hasPrefix:@"frida-server"] || [n hasPrefix:@"debugserver"])
            [r addObject:@{@"id": @"debug_server", @"detail": [NSString stringWithFormat:@"%@ is running (pid %@). Stop it when you are not debugging; it can give control of other processes.", HPlain(n), pid]}];
    }
    return r;
}

static NSDictionary *report(NSArray *weak, NSArray *risks, NSArray *notes, NSArray *changed, NSArray *failed) {
    NSMutableArray *files = [NSMutableArray array];
    NSUInteger manual = 0;
    for (NSDictionary *w in weak) {
        if (w[@"skip"]) manual++;
        [files addObject:@{@"path": w[@"path"], @"uid": w[@"uid"], @"gid": w[@"gid"], @"mode": [NSString stringWithFormat:@"%04o", [w[@"mode"] unsignedIntValue]],
                           @"reason": wording(w[@"reason"]), @"reason_code": w[@"reason"], @"skipped": wording(w[@"skip"]), @"skip_code": w[@"skip"] ?: @""}];
    }
    return @{@"files": files, @"summary": @{@"fixable": @(weak.count - manual), @"manual": @(manual)}, @"changed": changed, @"failed": failed, @"access_risks": risks,
             @"notes": [notes valueForKey:@"text"], @"note_items": HNoteItems(notes)};
}

NSDictionary *HHardenCheck(void) {
    NSMutableArray *notes = [NSMutableArray array];
    NSArray *weak = findWeak(notes);
    return report(weak, accessRisks(), notes, @[], @[]);
}

int HCmdHarden(NSString *mode, BOOL json) {
    if (!HNeedRoot()) return H_FAIL;
    if (!HJBRoot()) { HErr(@"/var/jb is missing; is the device jailbroken now?"); return H_FAIL; }
    int lock = -1;
    if (![mode isEqual:@"--check"] && (lock = HLockEtc()) < 0) return H_FAIL;
    if ([mode isEqual:@"--undo"]) { int rc = undo(json); close(lock); return rc; }
    BOOL fixing = [mode isEqual:@"--fix"];
    NSMutableArray *notes = [NSMutableArray array], *changed = [NSMutableArray array], *failed = [NSMutableArray array];
    NSArray *weak = findWeak(notes), *risks = accessRisks();
    int rc = fixing && weak.count ? fix(weak, changed, failed) : H_OK;
    if (lock >= 0) close(lock);
    NSUInteger left = fixing ? weak.count - changed.count : weak.count;
    if (!rc && (left || risks.count)) rc = H_FINDINGS;
    if (json) { HPrintJSON(report(weak, risks, notes, changed, failed)); return rc; }
    if (weak.count) HOut(@"%lu item(s) are writable by users other than root:", (unsigned long)weak.count);
    else HOut(@"No unsafe file permissions found in the checked folders.");
    for (NSDictionary *w in weak) HOut(@"  /var/jb/%@ - %@%@", HPlain(w[@"path"]), wording(w[@"reason"]), w[@"skip"] ? [@"; left alone: " stringByAppendingString:wording(w[@"skip"])] : @"");
    if (fixing && weak.count) HOut(@"Changed %lu item(s). Restore them with: sudo hisnctl harden --undo", (unsigned long)changed.count);
    for (NSString *f in failed) HErr(@"not changed: %@", HPlain(f));
    if (risks.count) HOut(@"\nAccess risks (reported only):");
    for (NSDictionary *k in risks) HOut(@"  %@", k[@"detail"]);
    for (NSDictionary *n in notes) HOut(@"  note: %@", HPlain(n[@"text"]));
    return rc;
}
