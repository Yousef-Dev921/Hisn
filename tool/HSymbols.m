#import "HUtil.h"
#import "../shared/hisn_policy.h"
#import "../shared/hisn_symcache.h"
#import <dlfcn.h>
#import <mach-o/dyld.h>
#import <objc/runtime.h>
#import <spawn.h>
#import <sys/stat.h>
#import <unistd.h>

static void *(*getImage)(const char *);
static void *(*findSymbol)(void *, const char *);
static void *find(const char *image, const char *name) {
    void *i = getImage(image);
    return i ? findSymbol(i, name) : NULL;
}

// Both repairs of backups change methods of Apple's backup programs, which run only while a backup is made. So `verify`
// often has no program to look at; look here whether the names exist on this iOS, in the program itself or in its library.
static BOOL hasNames(NSString *program, const char *class, const char *const *methods) {
    NSData *d = [NSData dataWithContentsOfFile:program options:NSDataReadingMappedAlways error:NULL];
    BOOL (^in)(const char *) = ^(const char *name) { return (BOOL)(d.length && memmem(d.bytes, d.length, name, strlen(name) + 1)); }; // with its final zero
    Class c = objc_getClass(class);
    if (!d || (!c && !in(class))) return NO;
    for (; *methods; methods++) {
        SEL s = sel_registerName(*methods);
        if (!in(*methods) && !(c && (class_getClassMethod(c, s) || class_getInstanceMethod(c, s)))) return NO;
    }
    return YES;
}

static NSArray<NSString *> *backupRepairs(void) {
    static const char *const files[] = {"isSQLiteFileHandle:result:error:", "copySQLiteFileAtPath:toPath:timeout:error:", "compactSQLiteDatabaseAtPath:toPath:error:", NULL}, *const restore[] = {"_handleRestoreMessage:", "_sendResponseMessageWithError:", NULL};
    NSString *agent = @"/usr/libexec/BackupAgent2", *daemon = @"/System/Library/PrivateFrameworks/MobileBackup.framework/backupd";
    dlopen("/System/Library/PrivateFrameworks/MobileBackup.framework/MobileBackup", RTLD_LAZY);
    NSMutableArray *out = [NSMutableArray array];
    if (hasNames(agent, "MBSQLiteFileHandle", files) && hasNames(daemon, "MBSQLiteFileHandle", files)) [out addObject:@"backup.files"];
    if (hasNames(agent, "MBDeviceManager", restore)) [out addObject:@"backup.restore"];
    return out;
}

// Runs in its own process, so a crash or hang in the symbol search cannot stop `apply`.
int HCmdSymbolsHelper(void) {
    if (!HNeedRoot()) return H_FAIL;
    if (!dlopen(HISN_WEBKIT_PATH, RTLD_NOW)) { HErr(@"cannot load WebKit: %s", dlerror()); return H_FAIL; }
    void *ek = dlopen("/var/jb/usr/lib/libellekit.dylib", RTLD_NOW);
    if (!ek) { HErr(@"cannot load ElleKit: %s", dlerror()); return H_FAIL; }
    getImage = (void *(*)(const char *))dlsym(ek, "MSGetImageByName");
    findSymbol = (void *(*)(void *, const char *))dlsym(ek, "MSFindSymbol");
    if (!getImage || !findSymbol) { HErr(@"ElleKit has no symbol search"); return H_FAIL; }
    static char buf[HISN_SYMS_MAX];
    int n = hisn_symcache_render(buf, sizeof buf, find);
    if (n > 0) for (NSString *key in backupRepairs()) strlcat(buf, [NSString stringWithFormat:@"0 %@\n", key].UTF8String, sizeof buf); // 0: no address, only a name
    if (n <= 0 || !hisn_symcache_seal(buf, sizeof buf)) { HErr(@"no WebKit functions were found"); return H_FAIL; }
    NSString *e = nil;
    if (!HWriteAtomic(@HISN_SYMS_PATH, [NSData dataWithBytes:buf length:strlen(buf)], &e)) { HErr(@"%@", e); return H_FAIL; }
    return H_OK;
}

static BOOL upToDate(const char *head) {
    struct stat st;
    if (lstat(HISN_SYMS_PATH, &st) || st.st_uid || (st.st_mode & 022)) return NO; // the libraries would refuse it
    NSData *d = HReadFile(@HISN_SYMS_PATH, HISN_SYMS_MAX, NULL);
    NSData *want = [[NSString stringWithFormat:@"%s\n", head] dataUsingEncoding:NSASCIIStringEncoding];
    return d.length > want.length && hisn_symcache_whole(d.bytes, d.length) && [[d subdataWithRange:NSMakeRange(0, want.length)] isEqual:want];
}

void HUpdateSymbols(void) {
    char head[64], self[PATH_MAX]; uint32_t size = sizeof self;
    if (!hisn_symcache_header(head)) { HErr(@"cannot identify this iOS build; symbols.conf was not updated"); return; }
    if (upToDate(head)) return;
    unlink(HISN_SYMS_PATH); // the libraries refuse it; `audit` and Settings take its names for functions that are usable
    char *argv[] = {self, "_symbols", NULL}, *envp[] = {"PATH=/var/jb/usr/bin:/usr/bin:/bin", NULL};
    pid_t pid;
    if (_NSGetExecutablePath(self, &size) || posix_spawn(&pid, self, NULL, NULL, argv, envp)) { HErr(@"could not start the symbol search; symbols.conf was not updated"); return; }
    if (HWaitChild(pid, 30000)) HErr(@"symbols.conf was not updated; the web feature switches may not work until `hisnctl apply` succeeds");
}
