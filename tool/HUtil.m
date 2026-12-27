#import "HUtil.h"
#import <fcntl.h>
#import <os/log.h>
#import <sys/file.h>
#import <sys/stat.h>
#import <signal.h>
#import <sys/sysctl.h>
#import <sys/wait.h>
#import <unistd.h>

// libproc is not in the public iOS SDK; both live in libSystem.
extern int proc_listallpids(void *buffer, int buffersize);
extern int proc_pidpath(int pid, void *buffer, uint32_t buffersize);

static void put(FILE *f, NSString *s) { fputs(s.UTF8String ?: "", f); fputc('\n', f); }
void HOut(NSString *fmt, ...) {
    va_list a; va_start(a, fmt); put(stdout, [[NSString alloc] initWithFormat:fmt arguments:a]); va_end(a);
}
void HErr(NSString *fmt, ...) {
    va_list a; va_start(a, fmt);
    NSString *s = [@"hisnctl: " stringByAppendingString:[[NSString alloc] initWithFormat:fmt arguments:a]];
    va_end(a);
    put(stderr, s);
    if (!isatty(STDERR_FILENO)) os_log_error(OS_LOG_DEFAULT, "%{public}@", s); // the launchd job has no terminal
}

void HPrintJSON(NSDictionary *obj) {
    NSMutableDictionary *o = [obj mutableCopy];
    o[@"schema"] = @1;
    NSData *d = [NSJSONSerialization dataWithJSONObject:o options:NSJSONWritingPrettyPrinted | NSJSONWritingSortedKeys | NSJSONWritingWithoutEscapingSlashes error:NULL];
    if (d) { fwrite(d.bytes, 1, d.length, stdout); fputc('\n', stdout); }
}

BOOL HNeedRoot(void) {
    if (geteuid() == 0) return YES;
    HErr(@"this command must run as root (try: sudo hisnctl ...)");
    return NO;
}

NSString *HRealPath(NSString *path) {
    char in[PATH_MAX], buf[PATH_MAX]; // fileSystemRepresentation throws on an empty or odd path, and some paths come from files
    return [path getFileSystemRepresentation:in maxLength:sizeof in] && realpath(in, buf) ? @(buf) : nil;
}
NSString *HJBRoot(void) {
    static NSString *root; static dispatch_once_t once;
    dispatch_once(&once, ^{ root = HRealPath(@"/var/jb"); });
    return root;
}

static NSString *errnoText(NSString *what, NSString *path) {
    return [NSString stringWithFormat:@"%@ %@: %s", what, path, strerror(errno)];
}

typedef NS_ENUM(int, ReadRule) { ReadAny, ReadMobile, ReadTrusted };
static NSData *readFile(NSString *path, size_t max, ReadRule rule, NSString **error) {
    char name[PATH_MAX];
    if (![path getFileSystemRepresentation:name maxLength:sizeof name]) { if (error) *error = @"empty or unreadable file name"; return nil; }
    int fd = open(name, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC);
    if (fd < 0) { if (error) *error = errno == ELOOP ? [path stringByAppendingString:@" is a symbolic link; links are not followed"] : errnoText(@"cannot open", path); return nil; }
    struct stat st;
    if (fstat(fd, &st) || !S_ISREG(st.st_mode) || st.st_size < 0 || (size_t)st.st_size > max) {
        close(fd);
        if (error) *error = [NSString stringWithFormat:@"%@ is not a regular file or is too large", path];
        return nil;
    }
    if (rule == ReadTrusted && (st.st_uid != H_TRUSTED_UID || (st.st_mode & 022))) { close(fd); return nil; }
    if (rule == ReadMobile && st.st_uid != 0 && st.st_uid != H_MOBILE) {
        close(fd);
        if (error) *error = [NSString stringWithFormat:@"%@ belongs to uid %u, not to mobile or root", path, st.st_uid];
        return nil;
    }
    NSMutableData *d = [NSMutableData dataWithLength:(NSUInteger)st.st_size];
    size_t got = 0; ssize_t n = 0;
    while (got < d.length && (n = read(fd, (char *)d.mutableBytes + got, d.length - got)) > 0) got += (size_t)n;
    if (n < 0) { if (error) *error = errnoText(@"cannot read", path); close(fd); return nil; }
    close(fd);
    d.length = got;
    return d;
}

NSData *HReadFile(NSString *path, size_t max, NSString **error) { return readFile(path, max, ReadAny, error); }
NSData *HReadTrusted(NSString *path, size_t max) { return readFile(path, max, ReadTrusted, NULL); }

NSData *HReadMobile(NSString *path, size_t max, NSString **error) { return readFile(path, max, ReadMobile, error); }

NSDictionary *HReadMobilePlist(NSString *path, size_t max, BOOL *broken) {
    struct stat st;
    *broken = NO;
    if (lstat(path.fileSystemRepresentation, &st) && errno == ENOENT) return @{};
    NSString *e = nil;
    NSData *d = HReadMobile(path, max, &e);
    id o = d ? [NSPropertyListSerialization propertyListWithData:d options:0 format:NULL error:NULL] : nil;
    if ([o isKindOfClass:NSDictionary.class]) return o;
    HErr(@"%@", e ?: [path stringByAppendingString:@" is not a valid property list"]);
    *broken = YES;
    return @{};
}
NSDictionary *HReadSettings(BOOL *broken) { return HReadMobilePlist(H_PREFS, 64 << 10, broken); }

static BOOL ensureEtc(NSString **error) {
    const char *dir = H_ETC.fileSystemRepresentation;
    struct stat st;
    if (mkdir(dir, 0755) && errno != EEXIST) { if (error) *error = errnoText(@"cannot create", H_ETC); return NO; }
    if (lstat(dir, &st) || !S_ISDIR(st.st_mode)) { if (error) *error = [H_ETC stringByAppendingString:@" is not a directory"]; return NO; }
    if ((st.st_uid || (st.st_mode & 022)) && (lchown(dir, 0, 0) || chmod(dir, 0755))) {
        if (error) *error = errnoText(@"cannot secure", H_ETC); return NO;
    }
    return YES;
}

BOOL HWriteAll(int fd, NSData *data) {
    for (size_t off = 0; off < data.length;) {
        ssize_t n = write(fd, (const char *)data.bytes + off, data.length - off);
        if (n <= 0) return NO;
        off += (size_t)n;
    }
    return YES;
}

BOOL HWriteAtomic(NSString *path, NSData *data, NSString **error) {
    if (!ensureEtc(error)) return NO;
    NSString *tmp = [NSString stringWithFormat:@"%@.tmp.%d", path, getpid()];
    const char *t = tmp.fileSystemRepresentation;
    unlink(t);
    int fd = open(t, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW | O_CLOEXEC, 0600);
    if (fd < 0) { if (error) *error = errnoText(@"cannot create", tmp); return NO; }
    BOOL ok = HWriteAll(fd, data) && !fchown(fd, 0, 0) && !fchmod(fd, 0644) && !fsync(fd);
    if (!ok && error) *error = errnoText(@"cannot write", tmp);
    close(fd);
    if (ok && rename(t, path.fileSystemRepresentation)) { ok = NO; if (error) *error = errnoText(@"cannot replace", path); }
    if (!ok) { unlink(t); return NO; }
    int dfd = open(path.stringByDeletingLastPathComponent.fileSystemRepresentation, O_RDONLY | O_CLOEXEC);
    if (dfd >= 0) { fsync(dfd); close(dfd); }
    return YES;
}

NSDictionary *HReadPlist(NSString *path) {
    NSData *d = HReadFile(path, 4 << 20, NULL);
    id o = d ? [NSPropertyListSerialization propertyListWithData:d options:0 format:NULL error:NULL] : nil;
    return [o isKindOfClass:NSDictionary.class] ? o : nil;
}
BOOL HWritePlist(NSString *path, NSDictionary *plist, NSString **error) {
    NSData *d = [NSPropertyListSerialization dataWithPropertyList:plist format:NSPropertyListXMLFormat_v1_0 options:0 error:NULL];
    if (!d) { if (error) *error = @"cannot encode property list"; return NO; }
    return HWriteAtomic(path, d, error);
}
id HReadJSON(NSString *path, NSString **error) {
    NSString *real = HRealPath(path);
    NSData *d = HReadFile(real ?: path, 32 << 20, error);
    if (!d) return nil;
    id o = [NSJSONSerialization JSONObjectWithData:d options:0 error:NULL];
    if (![o isKindOfClass:NSDictionary.class]) { if (error) *error = [path stringByAppendingString:@" is not valid JSON"]; return nil; }
    return o;
}

int HLockEtc(void) {
    NSString *e = nil;
    if (!ensureEtc(&e)) { HErr(@"%@", e); return -1; }
    int fd = open([H_ETC stringByAppendingString:@"/.lock"].fileSystemRepresentation, O_RDWR | O_CREAT | O_NOFOLLOW | O_CLOEXEC, 0600);
    if (fd < 0) { HErr(@"cannot lock %@: %s", H_ETC, strerror(errno)); return -1; }
    uint64_t end = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) + 5 * NSEC_PER_SEC; // by the clock: a sleep can last far longer than asked
    while (flock(fd, LOCK_EX | LOCK_NB)) {
        if ((errno != EWOULDBLOCK && errno != EINTR) || clock_gettime_nsec_np(CLOCK_UPTIME_RAW) >= end) {
            HErr(errno == EWOULDBLOCK ? @"another hisnctl is still working; try again in a moment" : @"cannot lock the settings folder");
            close(fd);
            return -1;
        }
        usleep(100000);
    }
    return fd;
}

int HWaitChild(pid_t pid, int milliseconds) {
    int st = 0; pid_t r = 0;
    // by the clock, not by the number of turns
    uint64_t end = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) + milliseconds * NSEC_PER_MSEC;
    for (;;) {
        BOOL last = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) >= end; // read before asking: one look comes after the limit
        r = waitpid(pid, &st, WNOHANG);
        if (r == pid || (r < 0 && errno != EINTR) || last) break;
        usleep(20000);
    }
    if (r != pid) { kill(pid, SIGKILL); while (waitpid(pid, &st, 0) < 0 && errno == EINTR) {} return -1; } // also ends a stopped child
    return WIFEXITED(st) ? WEXITSTATUS(st) : -1;
}

static NSString *sysctlString(const char *name) {
    char buf[256]; size_t len = sizeof buf - 1;
    if (sysctlbyname(name, buf, &len, NULL, 0)) return nil;
    buf[len] = 0;
    return @(buf);
}
NSString *HOSVersion(void) {
    NSString *v = sysctlString("kern.osproductversion");
    if (v.length) return v;
    NSOperatingSystemVersion o = NSProcessInfo.processInfo.operatingSystemVersion;
    return [NSString stringWithFormat:@"%ld.%ld.%ld", (long)o.majorVersion, (long)o.minorVersion, (long)o.patchVersion];
}
NSString *HBuild(void) { return sysctlString("kern.osversion") ?: @"unknown"; }
NSString *HModel(void) { return sysctlString("hw.machine") ?: @"unknown"; }
time_t HBootTime(void) {
    struct timeval t; size_t len = sizeof t;
    return sysctlbyname("kern.boottime", &t, &len, NULL, 0) ? 0 : t.tv_sec;
}

NSString *HPlain(NSString *s) {
    NSMutableCharacterSet *bad = [NSCharacterSet.controlCharacterSet mutableCopy];
    [bad formUnionWithCharacterSet:NSCharacterSet.newlineCharacterSet];
    s = [[s componentsSeparatedByCharactersInSet:bad] componentsJoinedByString:@" "];
    if (s.length > 200) s = [s substringToIndex:200];
    NSData *d = [s dataUsingEncoding:NSUTF8StringEncoding allowLossyConversion:YES]; // half characters would break the JSON
    return (d ? [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding] : nil) ?: @"?";
}
NSString *HPlainList(NSArray<NSString *> *names) {
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *n in names) [out addObject:HPlain(n)];
    return [out componentsJoinedByString:@", "];
}
void HNote(NSMutableArray *notes, NSString *code, NSString *subject, NSString *text) {
    [notes addObject:@{@"code": code, @"subject": subject, @"text": text}];
}
NSArray *HNoteItems(NSArray *notes) {
    NSMutableArray *out = [NSMutableArray array];
    for (NSDictionary *n in notes) [out addObject:[n dictionaryWithValuesForKeys:@[@"code", @"subject"]]];
    return out;
}

NSDictionary<NSNumber *, NSString *> *HProcesses(void) {
    NSMutableDictionary *out = [NSMutableDictionary dictionary];
    int pids[8192];
    int n = proc_listallpids(pids, sizeof pids);
    char path[4 * MAXPATHLEN];
    for (int i = 0; i < n && i < 8192; i++) {
        if (pids[i] <= 0) continue;
        int len = proc_pidpath(pids[i], path, sizeof path);
        if (len <= 0) continue;
        NSString *p = [[NSString alloc] initWithBytes:path length:(NSUInteger)len encoding:NSUTF8StringEncoding];
        if (p) out[@(pids[i])] = p;
    }
    return out;
}
