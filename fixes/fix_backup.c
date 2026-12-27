// CVE-2026-145459: a database file made by an attacker could run code in the program that makes backups.
//
// During a backup, iOS opens every file that looks like an SQLite database, copies it with SQLite and makes it smaller.
// That includes received files. Apple's fix in iOS 27.3.1 limits the folders whose files are opened this way.
// This patch does it in the same place, where the backup asks "is this file a database?":
//  1. Files in folders for received files are never opened as databases. The backup copies them like a photo.
//  2. All other databases are opened with the settings that SQLite recommends for untrusted files: nothing from the
//     file itself (triggers, views, unusual functions) runs.
// The list of folders below is Hisn's own, not Apple's. An analysis of iOS 27.3.1 (iCrazeiOS/MobileBackupFix) also names
// SMS/Parts, SMS/Recents and MessagesMetaData, which are not in it: their databases are still opened, as in 2.
// Databases of apps are not copied like a photo, although some apps keep received files next to them: Apple's way also
// leaves out what the user has deleted, and a plain copy would bring that into the backup.
#include "fix.h"
#include <dlfcn.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <sqlite3.h>
#include <stdio.h>
#include <string.h>
#include <substrate.h>

typedef bool (*ask_fn)(id, SEL, id, bool *, id *);
typedef bool (*copy_fn)(id, SEL, id, id, double, id *);
typedef bool (*compact_fn)(id, SEL, id, id, id *);
static ask_fn orig_ask;
static copy_fn orig_copy;
static compact_fn orig_compact;
static int (*orig_open)(const char *, sqlite3 **, int, const char *);
static int (*config)(sqlite3 *, int, ...);
static int (*run)(sqlite3 *, const char *, void *, void *, void *);
static __thread int foreign;   // above 0: this thread is copying a database of another app

static bool received(const char *path) {
    static const char *const folders[] = { "/Library/SMS/Attachments/", "/Library/SMS/StickerCache/", "/Documents/Inbox/", "/File Provider Storage/", "/Media/Downloads/" };
    for (size_t i = 0; i < sizeof folders / sizeof *folders; i++) if (strstr(path, folders[i])) return true;
    const char *mail = strstr(path, "/Library/Mail/");   // Mail's own index lies in this folder itself, the attachments in others inside
    return mail && strchr(mail + strlen("/Library/Mail/"), '/');
}

static bool is_database(id self, SEL cmd, id handle, bool *result, id *error) {
    if (!orig_ask(self, cmd, handle, result, error)) return false;
    SEL path = sel_registerName("path"), text = sel_registerName("fileSystemRepresentation");
    if (!result || !*result || !handle || !class_getInstanceMethod(object_getClass(handle), path)) return true;
    id p = ((id (*)(id, SEL))objc_msgSend)(handle, path);
    const char *s = p && class_getInstanceMethod(object_getClass(p), text) ? ((const char *(*)(id, SEL))objc_msgSend)(p, text) : NULL;
    if (s && received(s)) *result = false;
    return true;
}

static bool copy(id self, SEL cmd, id from, id to, double timeout, id *error) {
    foreign++;
    bool ok = orig_copy(self, cmd, from, to, timeout, error);
    foreign--;
    return ok;
}
static bool compact(id self, SEL cmd, id from, id to, id *error) {
    foreign++;
    bool ok = orig_compact(self, cmd, from, to, error);
    foreign--;
    return ok;
}

static int open_database(const char *path, sqlite3 **db, int flags, const char *vfs) {
    int rc = orig_open(path, db, flags, vfs);
    if (rc != SQLITE_OK || !foreign || !db || !*db) return rc;
    static const struct { int what, value; } safe[] = {
        { SQLITE_DBCONFIG_DEFENSIVE, 1 }, { SQLITE_DBCONFIG_TRUSTED_SCHEMA, 0 }, { SQLITE_DBCONFIG_ENABLE_TRIGGER, 0 }, { SQLITE_DBCONFIG_ENABLE_VIEW, 0 },
        { SQLITE_DBCONFIG_ENABLE_FTS3_TOKENIZER, 0 }, { SQLITE_DBCONFIG_ENABLE_LOAD_EXTENSION, 0 },
    };
    for (size_t i = 0; i < sizeof safe / sizeof *safe; i++) config(*db, safe[i].what, safe[i].value, NULL);
    run(*db, "PRAGMA cell_size_check=ON; PRAGMA mmap_size=0", NULL, NULL, NULL);
    return rc;
}

static bool here(void) { return strcmp(hisn_fix_program(), "backupd") == 0 || strcmp(hisn_fix_program(), "BackupAgent2") == 0; }

static bool install(void) {
    static const char name[] = "MBSQLiteFileHandle";
    Method ask = hisn_fix_method(name, true, "isSQLiteFileHandle:result:error:", "B40@0:8@16^B24^@32");
    Method copying = hisn_fix_method(name, true, "copySQLiteFileAtPath:toPath:timeout:error:", "B48@0:8@16@24d32^@40");
    Method compacting = hisn_fix_method(name, true, "compactSQLiteDatabaseAtPath:toPath:error:", "B40@0:8@16@24^@32");
    // Looked up here, so that programs without SQLite do not load it because of Hisn.
    void *open = dlsym(RTLD_DEFAULT, "sqlite3_open_v2");
    config = (__typeof__(config))dlsym(RTLD_DEFAULT, "sqlite3_db_config");
    run = (__typeof__(run))dlsym(RTLD_DEFAULT, "sqlite3_exec");
    if (!ask || !copying || !compacting || !open || !config || !run) return false;
    MSHookFunction(open, (void *)open_database, (void **)&orig_open);
    if (!orig_open) return false;
    orig_ask = (ask_fn)method_getImplementation(ask);
    orig_copy = (copy_fn)method_getImplementation(copying);
    orig_compact = (compact_fn)method_getImplementation(compacting);
    method_setImplementation(ask, (IMP)is_database);
    method_setImplementation(copying, (IMP)copy);
    method_setImplementation(compacting, (IMP)compact);
    return true;
}

const hisn_fix hisn_fix_BACKUP = {"/libsqlite3.dylib", here, install, true};
