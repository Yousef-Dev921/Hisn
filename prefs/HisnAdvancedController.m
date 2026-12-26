#import "HisnUI.h"

@implementation HisnAdvancedController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = HisnL(@"ADVANCED");
}

- (NSArray<HisnSection *> *)sections {
    __weak HisnAdvancedController *weakSelf = self;
    HisnStore *store = HisnMonitor.shared.store;
    NSDictionary *policy = store.policy;
    NSArray *changed = store.changedKeys;
    NSMutableArray *sections = [NSMutableArray array], *rows = [NSMutableArray array];

    for (NSString *value in @[@"full", @"baseline", @"off"]) {
        NSString *key = [@"JIT_" stringByAppendingString:value.uppercaseString];
        HisnRow *r = [HisnRow title:HisnL(key) sub:HisnL([key stringByAppendingString:@"_SUB"]) value:nil];
        r.checked = [policy[@"web.jit"] isEqual:value];
        if (r.checked && [changed containsObject:@"web.jit"]) r.note = HisnL(@"ADV_CHANGED");
        r.tap = ^{ [weakSelf saved:[store setValue:value forKey:@"web.jit"]]; };
        [rows addObject:r];
    }
    [sections addObject:[HisnSection header:HisnL(@"WEB_JIT") footer:nil rows:rows]];

    NSDictionary *footers = @{@"ADV_ALLOWED": @"ADV_ALLOWED_FOOTER", @"ADV_FIXES": @"ADV_FIXES_FOOTER"};
    NSString *last = nil, *version = HisnMonitor.shared.version;
    for (NSUInteger i = 0; i < HisnSwitchCount; i++) {
        NSString *key = HisnSwitches[i].key, *title = HisnTitleKey(key), *group = HisnSwitches[i].group;
        if (!HisnSwitchHere(key, version)) continue;
        if (![group isEqual:last]) {
            last = group;
            rows = [NSMutableArray array];
            [sections addObject:[HisnSection header:HisnL(group) footer:footers[group] ? HisnL(footers[group]) : nil rows:rows]];
        }
        HisnRow *r = [HisnRow title:HisnL(title) sub:HisnL([key isEqual:@"media.types"] && HVersionCompare(version, @"17.2") != NSOrderedAscending ? @"MEDIA_TYPES_SUB_17" : [title stringByAppendingString:@"_SUB"]) value:nil];
        r.symbol = HisnIconFor(key); r.tile = YES;
        r.color = @{@"ADV_ALLOWED": UIColor.systemBlueColor, @"ADV_EXTRA": UIColor.systemIndigoColor, @"ADV_IMAGES": UIColor.systemGreenColor}[group] ?: UIColor.systemOrangeColor;
        r.on = [policy[key] isEqual:@"1"];
        if ([changed containsObject:key]) r.note = HisnL(@"ADV_CHANGED");
        else if (!HisnFixNeeded(key, version)) r.note = HisnL(@"FIX_BY_APPLE");
        r.toggle = ^(BOOL on) { [weakSelf saved:[store setValue:on ? @"1" : @"0" forKey:key]]; };
        [rows addObject:r];
        ((HisnSection *)sections.lastObject).rows = rows;
    }
    if (changed.count) {
        HisnRow *reset = [HisnRow title:HisnL(@"RESET") sub:nil value:nil];
        reset.action = YES;
        reset.tap = ^{ [weakSelf alert:HisnL(@"RESET") body:[NSString stringWithFormat:HisnL(@"COUNT_ITEM"), HisnL(@"ADV_CHANGED"), HisnNumber((NSInteger)changed.count)] action:HisnL(@"RESET") handler:^{ [weakSelf saved:[store restoreLevelValues]]; }]; };
        [sections addObject:[HisnSection header:nil footer:nil rows:@[reset]]];
    }
    return sections;
}
@end
