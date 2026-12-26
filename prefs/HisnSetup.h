// The questions of Personal Setup, without any view, so they can be tested on macOS.
//
// Each question stands for a few settings, and an answer only sets those. There is no second place that remembers a
// choice: levels, Advanced and these questions all change the same settings, so they cannot disagree. No answer goes
// below level 1, and from iOS 16 on the strongest answers together are level 4.
#import "HisnLogic.h"

@interface HisnQuestion : NSObject
@property (nonatomic, copy, readonly) NSString *key;      // "SPEED": texts SU_SPEED, SU_SPEED_SUB; answers SU_SPEED_YES, SU_SPEED_NO, each with _SUB
@property (nonatomic, copy, readonly) NSString *symbol;
@property (nonatomic, copy, readonly) NSDictionary<NSString *, NSString *> *strong, *weak; // the settings; empty for the first question
@property (nonatomic, readonly) BOOL strongIsYes;         // is "yes" the answer that protects more?
@end

@interface HisnSetup : NSObject
- (instancetype)initWithPolicy:(NSDictionary<NSString *, NSString *> *)policy version:(NSString *)version;
@property (nonatomic, readonly) NSArray<HisnQuestion *> *questions;  // that make sense after the answers so far
@property (nonatomic, readonly) BOOL finished, targeted;             // all answered; might be attacked personally
- (void)answer:(HisnQuestion *)question strong:(BOOL)strong;
- (NSNumber *)answerTo:(HisnQuestion *)question;          // given here, or what the settings already say; nil: neither
- (BOOL)given:(HisnQuestion *)question;                   // answered here
- (BOOL)suggestionFor:(HisnQuestion *)question;           // for a person who is not sure: is it the strong answer?
- (NSDictionary<NSString *, NSString *> *)policy;         // the settings with the answers so far
- (NSDictionary<NSString *, NSString *> *)policyWith:(HisnQuestion *)question strong:(BOOL)strong; // to compare two answers
@end

NSInteger HisnNearestLevel(NSDictionary<NSString *, NSString *> *policy); // with the fewest settings that differ
