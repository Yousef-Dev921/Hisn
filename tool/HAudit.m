#import "HUtil.h"
#import <unistd.h>

static NSString *str(id v) { return [v isKindOfClass:NSString.class] ? v : [v isKindOfClass:NSNumber.class] ? [v stringValue] : @""; }

int HCmdAudit(BOOL json, BOOL all) {
    NSString *e = nil;
    NSDictionary *db = HReadJSON(H_DB, &e);
    NSArray *cves = db[@"cves"];
    if (![cves isKindOfClass:NSArray.class] || !cves.count) { HErr(@"cannot load the database: %@", e ?: @"it lists no CVEs"); return H_FAIL; }
    NSUInteger missing = [db[@"missing"] isKindOfClass:NSArray.class] ? [db[@"missing"] count] : 0;
    NSString *os = HOSVersion();
    BOOL killed = !access(H_KILL.fileSystemRepresentation, F_OK);
    NSDictionary *p = HCurrentPolicy(NULL);
    NSMutableDictionary *eff = [p mutableCopy];
    if (killed) eff[@"enabled"] = @"0";
    BOOL safe = HSafeModeMarker() != nil; // tweaks are not loaded then
    HLib libs = HInstalledLibs() & (safe ? HLibSettings : ~0ul); // those are settings of iOS
    NSSet *active = HActiveMitigations(eff, libs, os);
    NSDictionary *states = HMitigationStates(eff, libs, os);
    NSArray *order = @[@"none", @"detect", @"general", @"reduced", @"repaired", @"blocked"];
    NSMutableDictionary<NSString *, NSMutableArray *> *groups = [NSMutableDictionary dictionary];
    for (NSString *s in order) groups[s] = [NSMutableArray array];
    NSUInteger open = 0, presumed = 0, fixed = 0, unknown = 0, absent = 0, exploited = 0;
    for (NSDictionary *c in cves) {
        if (![c isKindOfClass:NSDictionary.class]) continue;
        HExposure x = HExposureOf(c, os);
        if (x == HExposureFixed) { fixed++; continue; }
        if (x == HExposureUnknown) { unknown++; continue; }
        if (x == HExposureAbsent) { absent++; continue; }
        if (x == HExposureOpen) open++; else presumed++;
        BOOL exp = [c[@"exp"] respondsToSelector:@selector(boolValue)] && [c[@"exp"] boolValue];
        exploited += exp;
        NSArray *m = [c[@"m"] isKindOfClass:NSArray.class] ? c[@"m"] : @[];
        [groups[HEffectiveStatus(c, eff, active)] addObject:@{
            @"id": str(c[@"id"]), @"component": [c[@"aka"] isKindOfClass:NSString.class] ? [NSString stringWithFormat:@"%@ (%@)", str(c[@"c"]), c[@"aka"]] : str(c[@"c"]), @"impact": str(c[@"imp"]), @"surface": str(c[@"surface"]),
            @"exploited": @(exp), @"exposure": x == HExposureOpen ? @"open" : @"presumed-open", @"mitigations": m}];
    }
    NSArray *sort = @[[NSSortDescriptor sortDescriptorWithKey:@"exploited" ascending:NO],
                      [NSSortDescriptor sortDescriptorWithKey:@"id" ascending:NO selector:@selector(localizedStandardCompare:)]];
    NSMutableDictionary *counts = [NSMutableDictionary dictionary];
    for (NSString *s in order) { [groups[s] sortUsingDescriptors:sort]; counts[s] = @(groups[s].count); }
    NSString *note = @"Only an iOS update fixes all of them.";
    if (json) {
        HPrintJSON(@{@"model": HModel(), @"ios": os, @"level": @([p[@"level"] integerValue]), @"enabled": eff[@"enabled"],
                     @"kill_switch": @(killed), @"safe_mode": @(safe), @"database_entries": @(cves.count), @"open": @(open), @"presumed_open": @(presumed),
                     @"fixed_in_this_ios": @(fixed), @"unknown": @(unknown), @"absent": @(absent), @"missing_advisories": @(missing), @"exploited_and_not_fixed": @(exploited), @"counts": counts, @"mitigations": states, @"groups": groups, @"note": note});
        return H_OK;
    }
    HOut(@"%@, iOS %@ - level %@%@", HModel(), os, p[@"level"], [eff[@"enabled"] isEqual:@"1"] ? @"" : @" (Hisn is turned off)");
    if (safe) HOut(@"Safe mode is on: Hisn is not loaded.");
    NSArray *noFunction = [states allKeysForObject:@"symbols"];
    if (noFunction.count) HOut(@"Not available on this iOS build and not counted: %@.", [[noFunction sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@", "]);
    if ([states[@"WEB_LDM_NATIVE"] isEqual:@"preference"]) HOut(@"Lockdown Mode for web pages is not set and not counted. Run as root: hisnctl apply");
    HOut(@"%lu known CVEs are not fixed in this iOS version. %lu more were only fixed in a newer major version and may affect this one too.", (unsigned long)open, (unsigned long)presumed);
    HOut(@"%lu of the CVEs in both groups were reported as exploited in the wild.", (unsigned long)exploited);
    if (absent) HOut(@"%lu more affect code that is not present in this iOS version; they are not counted.", (unsigned long)absent);
    if (unknown) HOut(@"%lu more have an unknown status in Apple's published data.", (unsigned long)unknown);
    if (missing) HOut(@"The database is incomplete: %lu Apple advisories are missing.", (unsigned long)missing);
    NSDictionary *title = @{@"none": @"Not covered (needs an iOS update)", @"detect": @"Detection only",
                            @"general": @"General hardening only (not counted: nothing shows that it affects these)",
                            @"reduced": @"Mitigated (harder to exploit, not fixed)",
                            @"repaired": @"Patched (services that do not load tweaks stay vulnerable)", @"blocked": @"Blocked by the current settings"};
    for (NSString *s in order) {
        NSArray *g = groups[s];
        HOut(@"\n%@: %lu", title[s], (unsigned long)g.count);
        NSUInteger shown = 0;
        for (NSDictionary *c in g) {
            if (!all && shown >= 15) break;
            HOut(@"  %@ %@  %@%@%@", [c[@"exploited"] boolValue] ? @"!" : @" ", c[@"id"], c[@"component"],
                 [c[@"exposure"] isEqual:@"presumed-open"] ? @" (presumed)" : @"",
                 [c[@"mitigations"] count] && ![s isEqual:@"none"] ? [NSString stringWithFormat:@"  [%@]", [c[@"mitigations"] componentsJoinedByString:@" "]] : @"");
            shown++;
        }
        if (shown < g.count) HOut(@"  ... and %lu more (use --all)", (unsigned long)(g.count - shown));
    }
    HOut(@"\n! = exploited in the wild. %@", note);
    return H_OK;
}
