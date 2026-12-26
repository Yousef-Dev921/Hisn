#import <Foundation/Foundation.h>

// Writes a temporary file in the same folder, then renames it: readers see the old or the new file, never a part of one.
BOOL HisnWritePlist(NSString *path, NSDictionary *plist, mode_t mode);

// Reads and writes the settings file directly. launchd watches this path, so a write that only reached cfprefsd would
// not be noticed. Keys are those of the policy ("web.webgl"); the file uses "_" instead of ".".
@interface HisnStore : NSObject
- (instancetype)initWithPath:(NSString *)path;
@property (nonatomic, readonly) NSString *path;
@property (nonatomic, copy) NSDictionary<NSString *, NSString *> *used; // the policy in use: taken when the file is damaged
- (NSDictionary *)settings;                            // as stored; never nil
- (NSDictionary<NSString *, NSString *> *)policy;      // what the settings ask for, with the level's values filled in
- (NSInteger)level;
- (NSArray<NSString *> *)changedKeys;                  // values that differ from the level
- (BOOL)rewrite;                                       // same content; makes launchd apply it again
- (BOOL)setEnabled:(BOOL)on;
- (BOOL)setLevel:(NSInteger)level;                     // also restores the values of the level
- (BOOL)setValue:(NSString *)value forKey:(NSString *)key; // stored only if it differs from the level
- (BOOL)restoreLevelValues;
- (BOOL)usePolicy:(NSDictionary<NSString *, NSString *> *)policy; // the answers of Personal Setup, in one write
@property (nonatomic, readonly) BOOL knowsSetup;       // Personal Setup was finished or closed once
@property (nonatomic, readonly) BOOL usedSetup;        // its answers were confirmed
- (BOOL)rememberSetup;
@end
