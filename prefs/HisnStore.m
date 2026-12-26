#import "HisnStore.h"
#import "HisnLogic.h"
#import "HisnSetup.h"
#import <sys/stat.h>
#import <unistd.h>

BOOL HisnWritePlist(NSString *path, NSDictionary *plist, mode_t mode) {
    NSData *data = [NSPropertyListSerialization dataWithPropertyList:plist format:NSPropertyListXMLFormat_v1_0 options:0 error:NULL];
    char name[PATH_MAX];
    if (!data || ![[path stringByAppendingString:@".XXXXXX"] getFileSystemRepresentation:name maxLength:sizeof name]) return NO;
    int fd = mkstemp(name);
    if (fd < 0) return NO;
    const uint8_t *p = data.bytes;
    size_t left = data.length;
    BOOL ok = YES;
    while (left && ok) {
        ssize_t n = write(fd, p, left);
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0) ok = NO;
        else { p += n; left -= (size_t)n; }
    }
    ok = ok && fchmod(fd, mode) == 0 && fsync(fd) == 0;
    if (close(fd) != 0) ok = NO;
    if (ok) ok = rename(name, path.fileSystemRepresentation) == 0;
    if (!ok) unlink(name);
    return ok;
}

static NSString *stored(NSString *key) { return [key stringByReplacingOccurrencesOfString:@"." withString:@"_"]; }

// The value for the file; nil if it is the one of the level.
static id differing(NSString *value, NSString *key, NSInteger level) {
    if ([HLevelDefaults(level)[key] isEqual:value]) return nil;
    return [value isEqual:@"0"] || [value isEqual:@"1"] ? @([value isEqual:@"1"]) : value;
}

@implementation HisnStore

- (instancetype)initWithPath:(NSString *)path {
    if ((self = [super init])) _path = [path copy];
    return self;
}

- (NSDictionary *)settings {
    NSData *data = [NSData dataWithContentsOfFile:_path];
    NSDictionary *s = HisnDict(data ? [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL] : nil);
    if (s || !_used || access(_path.fileSystemRepresentation, F_OK)) return s ?: @{};
    // The file is there but damaged. hisnctl keeps the old policy then, so the next change must not start from level 1.
    NSInteger level = [_used[@"level"] integerValue];
    NSMutableDictionary *kept = [@{@"level": @(level), @"enabled": @([_used[@"enabled"] isEqual:@"1"]), @"setup": @YES} mutableCopy];
    for (NSString *k in HisnChoiceKeys()) kept[stored(k)] = differing(_used[k], k, level);
    if ([_used[@"exclude"] length]) kept[@"exclude"] = _used[@"exclude"];
    return kept;
}

- (NSDictionary *)policy { return HBuildPolicy(self.settings, 0, [NSMutableArray array]); }
- (NSInteger)level { return [self.policy[@"level"] integerValue]; }

- (NSArray *)changedKeys {
    NSDictionary *mine = self.policy, *level = HLevelDefaults([mine[@"level"] integerValue]);
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *k in HisnChoiceKeys()) if (![mine[k] isEqual:level[k]]) [out addObject:k];
    return out;
}

- (BOOL)write:(void (^)(NSMutableDictionary *settings))change {
    NSMutableDictionary *s = [self.settings mutableCopy];
    if (change) change(s);
    return HisnWritePlist(_path, s, 0644);
}

- (BOOL)rewrite { return [self write:nil]; }
- (BOOL)setEnabled:(BOOL)on { return [self write:^(NSMutableDictionary *s) { s[@"enabled"] = @(on); }]; }

- (BOOL)restoreLevelValues {
    return [self write:^(NSMutableDictionary *s) { for (NSString *k in HisnChoiceKeys()) [s removeObjectForKey:stored(k)]; }];
}

- (BOOL)setLevel:(NSInteger)level {
    return [self write:^(NSMutableDictionary *s) {
        for (NSString *k in HisnChoiceKeys()) [s removeObjectForKey:stored(k)];
        s[@"level"] = @(level);
    }];
}

- (BOOL)setValue:(NSString *)value forKey:(NSString *)key {
    id v = differing(value, key, self.level);
    return [self write:^(NSMutableDictionary *s) { s[stored(key)] = v; }];
}

- (BOOL)usePolicy:(NSDictionary *)policy {
    NSInteger level = HisnNearestLevel(policy);
    return [self write:^(NSMutableDictionary *s) {
        s[@"level"] = @(level);
        s[@"enabled"] = @YES; // the button says "use"
        s[@"setup"] = @2;
        for (NSString *k in HisnChoiceKeys()) s[stored(k)] = differing(policy[k], k, level);
    }];
}

- (BOOL)knowsSetup { return HisnInt(self.settings[@"setup"]) != 0; }
- (BOOL)usedSetup { return HisnInt(self.settings[@"setup"]) == 2; }
- (BOOL)rememberSetup { return self.knowsSetup || [self write:^(NSMutableDictionary *s) { s[@"setup"] = @YES; }]; }
@end
