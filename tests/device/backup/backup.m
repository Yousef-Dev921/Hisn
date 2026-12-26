// Calls Apple's own backup code on ordinary databases, without and with the repair
// backup.files, and checks that backup.restore refuses (fixes/fix_backup.c, fix_restore.c). Nothing is backed up or restored.
// usage: backup LIBRARY FOLDER            LIBRARY is made by as_library.py; FOLDER is created and removed again
#import <Foundation/Foundation.h>
#import <CommonCrypto/CommonDigest.h>
#import <dlfcn.h>
#import <objc/message.h>
#import <objc/runtime.h>
#import <sqlite3.h>
#import <sys/time.h>
#include "../../../fixes/fix.h"

static unsigned refused[HISN_FIX_COUNT];
static const char *program = "BackupAgent2";
void hisn_fix_refused(hisn_fix_id id) { refused[id]++; }
const char *hisn_fix_program(void) { return program; }
bool hisn_fix_in_bundle(void) { return false; }

static int failures, checks;
#define CHECK(x, ...) do { checks++; if (!(x)) { failures++; printf("FAIL line %d: %s ", __LINE__, #x); printf(__VA_ARGS__); printf("\n"); } } while (0)

static NSString *contents(NSString *path, BOOL alone) {   // every row of every table, and the definitions
    sqlite3 *db = NULL;
    NSMutableString *out = [NSMutableString string];
    NSString *url = [NSString stringWithFormat:@"file:%@%@", path, alone ? @"?immutable=1" : @""];   // a copy has no transaction files
    if (sqlite3_open_v2(url.UTF8String, &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_URI, NULL)) return @"cannot open";
    NSMutableArray *ask = [NSMutableArray arrayWithObject:@"SELECT type,name,tbl_name,sql FROM sqlite_master ORDER BY 1,2"];
    sqlite3_stmt *s;
    if (!sqlite3_prepare_v2(db, "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY 1", -1, &s, NULL)) {
        while (sqlite3_step(s) == SQLITE_ROW) [ask addObject:[NSString stringWithFormat:@"SELECT * FROM \"%s\"", sqlite3_column_text(s, 0)]];
        sqlite3_finalize(s);
    } else [out appendFormat:@"error %s", sqlite3_errmsg(db)];
    for (NSString *q in ask) {
        if (sqlite3_prepare_v2(db, q.UTF8String, -1, &s, NULL)) { [out appendFormat:@"error %s\n", sqlite3_errmsg(db)]; continue; }
        [out appendFormat:@"-- %@\n", q];
        while (sqlite3_step(s) == SQLITE_ROW) {
            for (int i = 0; i < sqlite3_column_count(s); i++) {
                const void *b = sqlite3_column_blob(s, i);
                [out appendFormat:@"%d:%@|", sqlite3_column_type(s, i), b ? [[NSData dataWithBytes:b length:(NSUInteger)sqlite3_column_bytes(s, i)] base64EncodedStringWithOptions:0] : @""];
            }
            [out appendString:@"\n"];
        }
        sqlite3_finalize(s);
    }
    sqlite3_close(db);
    return out;
}

static NSString *digest(NSString *s) {
    unsigned char d[CC_SHA256_DIGEST_LENGTH];
    NSData *u = [s dataUsingEncoding:NSUTF8StringEncoding];
    CC_SHA256(u.bytes, (CC_LONG)u.length, d);
    return [[NSData dataWithBytes:d length:8] base64EncodedStringWithOptions:0];
}

static sqlite3 *make(NSString *path, NSString *journal, NSArray *sql) {
    sqlite3 *db = NULL;
    [NSFileManager.defaultManager createDirectoryAtPath:path.stringByDeletingLastPathComponent withIntermediateDirectories:YES attributes:nil error:nil];
    sqlite3_open(path.fileSystemRepresentation, &db);
    char *e = NULL;
    for (NSString *q in [@[[@"PRAGMA journal_mode=" stringByAppendingString:journal]] arrayByAddingObjectsFromArray:sql])
        if (sqlite3_exec(db, q.UTF8String, NULL, NULL, &e)) { printf("note: %s: %s\n", path.lastPathComponent.UTF8String, e); sqlite3_free(e); }
    return db;
}
static void age(NSString *path, int seconds) {
    struct timeval t[2] = {{time(NULL) - seconds, 0}, {time(NULL) - seconds, 0}};
    utimes(path.fileSystemRepresentation, t);
}

static Class C;
static int isDatabase(NSString *path) {
    BOOL r = NO; NSError *e = nil;
    BOOL ok = ((BOOL (*)(id, SEL, id, BOOL *, NSError * __autoreleasing *))objc_msgSend)(C, sel_registerName("isSQLiteFileAtPath:result:error:"), path, &r, &e);
    return ok ? r : -1;
}
static BOOL copyDatabase(NSString *a, NSString *b, NSError **e) { return ((BOOL (*)(id, SEL, id, id, NSError * __autoreleasing *))objc_msgSend)(C, sel_registerName("copySQLiteFileAtPath:toPath:error:"), a, b, e); }
static BOOL compactDatabase(NSString *a, NSString *b, NSError **e) { return ((BOOL (*)(id, SEL, id, id, NSError * __autoreleasing *))objc_msgSend)(C, sel_registerName("compactSQLiteDatabaseAtPath:toPath:error:"), a, b, e); }

int main(int argc, char **argv) { @autoreleasepool {
    if (argc < 3 || !dlopen(argv[1], RTLD_NOW)) { printf("%s\n", argc < 3 ? "usage: backup LIBRARY FOLDER" : dlerror()); return 2; }
    C = objc_getClass("MBSQLiteFileHandle");
    NSString *root = @(argv[2]);
    NSFileManager *fm = NSFileManager.defaultManager;
    if ([fm fileExistsAtPath:root]) { printf("%s exists already\n", argv[2]); return 2; }
    NSArray *people = @[@"CREATE TABLE people(id INTEGER PRIMARY KEY, name TEXT COLLATE NOCASE, photo BLOB, born REAL DEFAULT 3.5)",
        @"WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i<3000) INSERT INTO people SELECT i, 'name '||i, randomblob(200), i/3.0 FROM n", @"DELETE FROM people WHERE id%3=0"];
    NSDictionary *kinds = @{
        @"plain": people, @"empty": @[],
        @"index": [people arrayByAddingObjectsFromArray:@[@"CREATE UNIQUE INDEX a ON people(name,id)", @"CREATE INDEX b ON people(lower(name)) WHERE born>5", @"CREATE INDEX c ON people(born DESC)"]],
        @"trigger": [people arrayByAddingObjectsFromArray:@[@"CREATE TABLE log(t)", @"CREATE TRIGGER t AFTER INSERT ON people BEGIN INSERT INTO log VALUES(new.name); END", @"INSERT INTO people(name) VALUES('x')", @"CREATE VIEW v AS SELECT name FROM people WHERE id<9"]],
        @"noid": @[@"CREATE TABLE k(a TEXT, b INT, c GENERATED ALWAYS AS (b*2) STORED, d AS (b+1), PRIMARY KEY(a,b)) WITHOUT ROWID", @"INSERT INTO k(a,b) VALUES('x',1),('y',2)"],
        @"fts4": @[@"CREATE VIRTUAL TABLE f USING fts4(body, tokenize=porter)", @"INSERT INTO f VALUES('some words to find'),('other words')"],
        @"fts5": @[@"CREATE VIRTUAL TABLE f USING fts5(body, title)", @"INSERT INTO f VALUES('some words to find','a'),('other words','b')"],
        @"rtree": @[@"CREATE VIRTUAL TABLE r USING rtree(id,x0,x1,y0,y1)", @"INSERT INTO r VALUES(1,0,1,0,1),(2,5,6,5,6)"],
        @"autoinc": @[@"CREATE TABLE q(id INTEGER PRIMARY KEY AUTOINCREMENT, v CHECK(length(v)<9), w REFERENCES q(id) ON DELETE CASCADE)", @"INSERT INTO q(v) VALUES('a'),('b')", @"PRAGMA user_version=42", @"PRAGMA application_id=77", @"ANALYZE"],
        @"coredata": @[@"CREATE TABLE ZITEM (Z_PK INTEGER PRIMARY KEY, Z_ENT INTEGER, Z_OPT INTEGER, ZNAME VARCHAR, ZDATA BLOB)", @"CREATE TABLE Z_METADATA (Z_VERSION INTEGER PRIMARY KEY, Z_UUID VARCHAR(255), Z_PLIST BLOB)", @"INSERT INTO ZITEM VALUES(1,1,1,'n',x'00ff')", @"INSERT INTO Z_METADATA VALUES(1,'u',x'62706c')"],
        @"utf16": @[@"PRAGMA encoding='UTF-16'", @"CREATE TABLE t(a)", @"INSERT INTO t VALUES('نص عربي 😀')"],
        @"vacuum": [@[@"PRAGMA page_size=1024", @"PRAGMA auto_vacuum=2"] arrayByAddingObjectsFromArray:people],
    };
    NSMutableDictionary *before = [NSMutableDictionary dictionary];
    for (int with = 0; with < 2; with++) {
        if (with) CHECK(hisn_fix_BACKUP.here() && hisn_fix_BACKUP.install(), "the repair is in place");
        for (NSString *kind in [kinds.allKeys sortedArrayUsingSelector:@selector(compare:)]) for (NSString *journal in @[@"delete", @"wal"]) @autoreleasepool {
            NSString *path = [NSString stringWithFormat:@"%@/%d/Containers/Data/Application/A/Documents/%@-%@.db", root, with, kind, journal], *key = path.lastPathComponent;
            sqlite3 *db = make(path, journal, kinds[kind]);   // stays open, as in an app that is running
            NSString *want = contents(path, NO);
            NSError *e = nil;
            CHECK(isDatabase(path) == ([kind isEqual:@"empty"] && [journal isEqual:@"delete"] ? 0 : 1), "%s with=%d got %d", key.UTF8String, with, isDatabase(path));
            NSMutableString *line = [NSMutableString string];
            for (int way = 0; way < 2; way++) {
                NSString *to = [path stringByAppendingFormat:@".%d", way];
                BOOL ok = way ? compactDatabase(path, to, &e) : copyDatabase(path, to, &e);
                NSString *got = ok ? contents(to, YES) : @"failed";
                [line appendFormat:@"%d,%d,%@;", ok, [got isEqual:want], ok ? @"" : [e.localizedDescription componentsSeparatedByString:@"/"].lastObject];
                if (ok && !([kind isEqual:@"empty"] && [journal isEqual:@"delete"])) CHECK([got isEqual:want], "%s way=%d with=%d", key.UTF8String, way, with);   // 0 bytes: no database, the backup never does this
            }
            if (!with) before[key] = [line copy];
            else CHECK([before[key] isEqual:line], "%s before=%s now=%s", key.UTF8String, [before[key] UTF8String], line.UTF8String);
            if (!with) printf("%-18s %s %s\n", key.UTF8String, digest(want).UTF8String, line.UTF8String);
            sqlite3_close(db);
        }
    }
    // Which files does the backup still open as databases?
    for (NSString *folder in @[@"Library/SMS/Attachments/ab/11/X", @"Library/Mail/MessageData/7", @"Containers/Data/Application/A/Documents/Inbox", @"Containers/Shared/AppGroup/B/File Provider Storage", @"Media/Downloads"]) {
        NSString *path = [NSString stringWithFormat:@"%@/%@/received.db", root, folder];
        sqlite3_close(make(path, @"delete", people));
        CHECK(isDatabase(path) == 0, "%s", folder.UTF8String);
    }
    NSString *app = [root stringByAppendingString:@"/Containers/Shared/AppGroup/B/media/c.sqlite"], *system = [root stringByAppendingString:@"/Library/Notes/notes.sqlite"];
    sqlite3_close(make(app, @"delete", people)); sqlite3_close(make(system, @"delete", people));
    for (NSString *path in @[app, system]) { CHECK(isDatabase(path) == 1, "%s", path.UTF8String); age(path, 3600); CHECK(isDatabase(path) == 1, "%s, at rest", path.UTF8String); }
    // What was deleted does not come back in a copy
    NSError *none = nil; NSString *small = [app stringByAppendingString:@".copy"];
    sqlite3_close(make(app, @"delete", @[@"CREATE TABLE notes(t)", @"WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i<3000) INSERT INTO notes SELECT 'deleted note '||i FROM n", @"DELETE FROM notes WHERE rowid>10"]));
    CHECK(compactDatabase(app, small, &none), "compact");
    NSData *left = [NSData dataWithContentsOfFile:small], *word = [@"deleted note 2999" dataUsingEncoding:NSUTF8StringEncoding];
    CHECK(left.length && [left rangeOfData:word options:0 range:NSMakeRange(0, left.length)].location == NSNotFound, "a deleted row is in the copy");
    NSString *photo = [root stringByAppendingString:@"/Library/SMS/Attachments/ab/11/X/photo.jpg"];
    [[@"not a database" dataUsingEncoding:NSUTF8StringEncoding] writeToFile:photo atomically:YES];
    CHECK(isDatabase(photo) == 0, "photo"); CHECK(isDatabase([root stringByAppendingString:@"/missing.db"]) != 1, "missing");
    [fm removeItemAtPath:root error:nil];
    // Restoring: Apple's class gets the message, Hisn answers, and Apple's own code turns the answer into a reply.
    Class manager = objc_getClass("MBDeviceManager");
    CHECK(manager && hisn_fix_RESTORE.here() && hisn_fix_RESTORE.install(), "the refusal is in place");
    Method reply = class_getInstanceMethod(manager, sel_registerName("_sendResponseMessageWithCode:description:"));
    CHECK(reply, "reply");
    __block int replies = 0;
    if (reply) {
        method_setImplementation(reply, imp_implementationWithBlock(^(id me, long long code, NSString *text) { (void)me; replies++; printf("reply to the computer: %lld %s\n", code, text.UTF8String); CHECK(code == 1 && text.length, "an error"); }));
        id m = class_createInstance(manager, 0);
        ((void (*)(id, SEL, id))objc_msgSend)(m, sel_registerName("_handleRestoreMessage:"), @{@"MessageName": @"Restore", @"Options": @{}});
        CHECK(replies == 1 && refused[HISN_FIX_RESTORE] == 1, "one answer, got %d", replies);
        (void)CFBridgingRetain(m);   // never set up, so it must not be torn down either
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
} }
