#import "HisnSetup.h"

NSInteger HisnNearestLevel(NSDictionary *policy) {
    NSInteger best = 1;
    NSUInteger fewest = NSUIntegerMax;
    for (NSInteger level = 1; level <= HISN_LEVELS; level++) {
        NSUInteger n = 0;
        for (NSString *k in HisnChoiceKeys()) n += ![policy[k] isEqual:HLevelDefaults(level)[k]];
        if (n < fewest) { fewest = n; best = level; }
    }
    return best;
}

@implementation HisnQuestion
+ (instancetype)key:(NSString *)key symbol:(NSString *)symbol yes:(BOOL)yes strong:(NSDictionary *)strong {
    HisnQuestion *q = [self new];
    q->_key = key; q->_symbol = symbol; q->_strongIsYes = yes; q->_strong = strong;
    NSMutableDictionary *weak = [NSMutableDictionary dictionary];
    for (NSString *k in strong) weak[k] = HLevelDefaults(1)[k];
    q->_weak = weak;
    return q;
}
@end

@implementation HisnSetup {
    NSDictionary *_start;
    NSArray<HisnQuestion *> *_all;
    BOOL _old; // iOS 15 has no Lockdown Mode
    NSMutableDictionary<NSString *, NSNumber *> *_answers; // by question; YES: the strong one
}

- (instancetype)initWithPolicy:(NSDictionary *)policy version:(NSString *)version {
    if (!(self = [super init])) return nil;
    _start = [policy copy];
    _answers = [NSMutableDictionary dictionary];
    _all = @[
        [HisnQuestion key:@"RISK" symbol:@"target" yes:YES strong:@{}],
        [HisnQuestion key:@"SPEED" symbol:@"web.speed" yes:YES strong:@{@"web.jit": @"off"}],
        [HisnQuestion key:@"SIMPLE" symbol:@"web.simple" yes:YES strong:@{@"web.native_lockdown": @"1", @"web.mathml": @"0"}],
        [HisnQuestion key:@"GAMES" symbol:@"web.cube" yes:NO strong:@{@"web.webgl": @"0", @"web.webaudio": @"0"}],
        [HisnQuestion key:@"CALLS" symbol:@"web.calls" yes:NO strong:@{@"web.webrtc": @"0"}],
        [HisnQuestion key:@"RARE" symbol:@"web.rare" yes:NO strong:@{@"web.extras": @"0"}],
        [HisnQuestion key:@"MODELS" symbol:@"file.cube" yes:NO strong:@{@"media.models": @"1"}],
        [HisnQuestion key:@"AIRDROP" symbol:@"drop.ask" yes:NO strong:@{@"airdrop.ask": @"1"}],
        [HisnQuestion key:@"RESTORE" symbol:@"phone.down" yes:NO strong:@{@"backup.restore": @"1"}],
        [HisnQuestion key:@"LOCK" symbol:@"phone.lock" yes:NO strong:@{@"lock.screen": @"1"}]];
    _old = !HHasLockdown(version);
    if (!HAirDropCanAsk()) _all = [_all filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"key != 'AIRDROP'"]];
    return self;
}

- (BOOL)chose:(NSString *)key { return _answers[key].boolValue; }
- (BOOL)targeted { return [self chose:@"RISK"]; }

// Who wants fast websites does not want simple ones either, and simple ones have none of the features asked about next.
- (BOOL)asks:(NSString *)key {
    if ([key isEqual:@"SIMPLE"]) return !_old && [self chose:@"SPEED"]; // on iOS 15 its weak answer is used
    if ([@[@"GAMES", @"CALLS", @"RARE"] containsObject:key]) return !([self chose:@"SPEED"] && [self chose:@"SIMPLE"]);
    return YES;
}

- (NSArray *)questions {
    return [_all filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(HisnQuestion *q, id __unused b) { return [self asks:q.key]; }]];
}

- (BOOL)finished {
    for (HisnQuestion *q in self.questions) if (!_answers[q.key]) return NO;
    return YES;
}

- (void)answer:(HisnQuestion *)q strong:(BOOL)strong {
    if (!q.strong.count && _answers[q.key] && [self chose:q.key] != strong) { _start = self.policy; [_answers removeAllObjects]; } // other suggestions now: ask again, with the old answers marked
    _answers[q.key] = @(strong);
}
- (BOOL)given:(HisnQuestion *)q { return _answers[q.key] != nil; }

- (NSNumber *)answerTo:(HisnQuestion *)q {
    if (_answers[q.key] || !q.strong.count) return _answers[q.key];
    BOOL strong = YES, weak = YES;
    for (NSString *k in q.strong) { strong &= [_start[k] isEqual:q.strong[k]]; weak &= [_start[k] isEqual:q.weak[k]]; }
    return strong ? @YES : weak ? @NO : nil;
}

- (BOOL)suggestionFor:(HisnQuestion *)q { return q.strong.count && self.targeted; }

- (NSDictionary *)policyFrom:(NSDictionary *)answers {
    NSMutableDictionary *p = [_start mutableCopy];
    BOOL simple = [answers[@"SPEED"] boolValue] && [answers[@"SIMPLE"] boolValue];
    for (HisnQuestion *q in _all) {
        NSNumber *a = answers[q.key];
        if (simple && [@[@"GAMES", @"CALLS", @"RARE"] containsObject:q.key]) a = @YES;       // included, not asked
        if ([q.key isEqual:@"SIMPLE"] && answers[@"SPEED"] && !simple) a = @NO;
        if (a) [p addEntriesFromDictionary:a.boolValue ? q.strong : q.weak];
    }
    p[@"level"] = [NSString stringWithFormat:@"%ld", (long)HisnNearestLevel(p)];
    p[@"enabled"] = @"1"; // the last button says "use"
    return p;
}

- (NSDictionary *)policy { return [self policyFrom:_answers]; }

- (NSDictionary *)policyWith:(HisnQuestion *)q strong:(BOOL)strong {
    NSMutableDictionary *a = [_answers mutableCopy];
    a[q.key] = @(strong);
    return [self policyFrom:a];
}
@end
