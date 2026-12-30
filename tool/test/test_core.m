#import "../HCore.h"
#include "../../shared/hisn_policy.h"
static int fails;
#define T(x) do { if (!(x)) { fails++; printf("FAIL line %d: %s\n", __LINE__, #x); } } while (0)
int main(void) { @autoreleasepool {
    T(HVersionCompare(@"16.5", @"16.5.0") == NSOrderedSame);
    T(HVersionCompare(@"16.5", @"16.10") == NSOrderedAscending);
    T(HVersionCompare(@"16.5.1", @"16.5") == NSOrderedDescending);
#define FIX(...) HExposureOf(@{@"fix": __VA_ARGS__}, @"16.5")
    T(FIX(@{@"16": @"16.6", @"15": @"15.7.8"}) == HExposureOpen);
    T(FIX(@{@"16": @"16.5"}) == HExposureFixed);
    T(FIX(@{@"17": @"17.0", @"15": @"15.8"}) == HExposurePresumedOpen);
    T(FIX(@{@"15": @"15.8"}) == HExposureUnknown && FIX(@{@"15": @"15.4.1"}) == HExposureFixed);
    T(HExposureOf(@{}, @"16.5") == HExposureUnknown && FIX(@"junk") == HExposureUnknown);
    NSDictionary *late = @{@"fix": @{@"18": @"18.2"}, @"absent": @"16.5"};
    T(HExposureOf(late, @"15.8") == HExposureAbsent && HExposureOf(late, @"16.5") == HExposureAbsent && HExposureOf(late, @"16.5.1") == HExposurePresumedOpen);
    T(HExposureOf(late, @"18.2") == HExposureFixed && HExposureOf(@{@"fix": @{@"16": @"16.6"}, @"absent": @7}, @"16.5") == HExposureOpen);

    NSMutableArray *w = [NSMutableArray array];
    NSDictionary *p = HBuildPolicy(@{}, 0, w);
    T([p isEqual:HLevelDefaults(1)] && !w.count);
    p = HBuildPolicy(@{@"level": @3, @"web_webgl": @YES, @"web_jit": @"evil\nenabled=0", @"media_types": @7, @"exclude": @"com.a.b, com.c"}, 0, w);
    T([p[@"level"] isEqual:@"3"] && [p[@"web.webgl"] isEqual:@"1"] && [p[@"web.jit"] isEqual:@"off"]);
    T([p[@"media.types"] isEqual:@"1"] && [p[@"exclude"] isEqual:@"com.a.b,com.c"] && w.count == 2);
    T(!HNormalizeValue(@"exclude", @"com.a\nlevel=1") && !HNormalizeValue(@"level", @(HISN_LEVELS + 1)) && !HNormalizeValue(@"level", @1.5) && !HNormalizeValue(@"nope", @"1"));
    T([HBuildPolicy(@{@"level": @"9"}, 0, w)[@"level"] isEqual:@"1"] && [HBuildPolicy(@{@"level": @1}, 3, w)[@"level"] isEqual:@"3"]);

    NSData *d = [HSerializePolicy(p) dataUsingEncoding:NSASCIIStringEncoding];
    T([HParsePolicy(d) isEqual:p]);
    T(!HParsePolicy([@"version=1\nlevel=2\nweb.jit=x\n" dataUsingEncoding:NSASCIIStringEncoding]));
    T(!HParsePolicy([@"level=2\n" dataUsingEncoding:NSASCIIStringEncoding]) && !HParsePolicy(nil));

    // The library and the tool must read the same defaults from a file that names only the level.
    for (int l = 1; l <= HISN_LEVELS; l++) {
        hisn_policy c; hisn_policy_defaults(&c, 1);
        NSString *t = [NSString stringWithFormat:@"version=1\nlevel=%d\n", l];
        hisn_policy_parse(&c, t.UTF8String, t.length);
        NSDictionary *have = @{@"enabled": @(c.enabled), @"level": @(c.level), @"web.jit": @[@"full", @"baseline", @"off"][c.web_jit], @"web.webgl": @(c.web_webgl), @"web.webaudio": @(c.web_webaudio),
            @"web.webrtc": @(c.web_webrtc), @"web.mathml": @(c.web_mathml), @"web.xslt": @(c.web_xslt), @"web.extras": @(c.web_extras), @"web.sandbox": @(c.web_sandbox),
            @"web.native_lockdown": @(c.web_native_lockdown), @"media.types": @(c.media_types), @"media.verify": @(c.media_verify), @"msg.rare_previews": @(c.msg_rare), @"exclude": @"", @"lock.screen": HLevelDefaults(l)[@"lock.screen"], @"airdrop.ask": HLevelDefaults(l)[@"airdrop.ask"], // only hisnctl uses those two
#define X(id, name, key, mitigation, first, cve, since, fixed, program) @key: @(c.fix[HISN_FIX_##id]),
            HISN_FIX_LIST(X)
#undef X
        };
        for (NSString *k in HPolicyKeys()) if (![[have[k] description] isEqual:HLevelDefaults(l)[k]]) { fails++; printf("FAIL level %d: %s differs from shared/hisn_policy.c\n", l, k.UTF8String); }
        T(have.count == HPolicyKeys().count);
    }
    // The libraries read every setting that the tool writes: each one turned round, and only that one changes.
    for (NSString *k in HPolicyKeys()) {
        if (![k containsString:@"."] || [@[@"web.jit", @"lock.screen", @"airdrop.ask"] containsObject:k]) continue; // three modes; only hisnctl uses the last two
        hisn_policy a, b;
        hisn_policy_defaults(&a, 1); b = a;
        NSString *t = [NSString stringWithFormat:@"version=1\nlevel=1\n%@=%d\n", k, ![HLevelDefaults(1)[k] boolValue]];
        hisn_policy_parse(&b, t.UTF8String, t.length);
        int changed = 0;
        for (size_t i = 0; i < sizeof a; i++) changed += ((char *)&a)[i] != ((char *)&b)[i];
        if (changed != 1) { fails++; printf("FAIL shared/hisn_policy.c does not read %s\n", k.UTF8String); }
    }

#define ON(p, libs, os) HActiveMitigations(p, libs, os)
#define ST(cve, p, libs, os) HEffectiveStatus(cve, p, ON(p, libs, os))
    NSDictionary *jit = @{@"m": @[@"WEB_JIT_OPT_OFF", @"WEB_JIT_OFF"], @"s": @{@"1": @"reduced", @"2": @"reduced", @"3": @"blocked", @"4": @"blocked"}};
    NSDictionary *l1 = HLevelDefaults(1), *l2 = HLevelDefaults(2), *l3 = HLevelDefaults(3), *l4 = HLevelDefaults(4);
    T([ST(jit, l1, HLibAll, @"16.5") isEqual:@"reduced"] && [ST(jit, l3, HLibAll, @"16.5") isEqual:@"blocked"]);
    NSDictionary *both = @{@"m": @[@"WEB_EXTRAS_OFF", @"WEB_JIT_OFF"], @"s": @{@"1": @"none", @"2": @"blocked", @"3": @"blocked", @"4": @"blocked"}}; // the first of the two already closes it
    T([ST(jit, l2, HLibAll, @"16.5") isEqual:@"reduced"] && [ST(both, l2, HLibAll, @"16.5") isEqual:@"blocked"] && [ST(both, l1, HLibAll, @"16.5") isEqual:@"none"] && [l2[@"web.jit"] isEqual:l1[@"web.jit"]]);
    NSDictionary *order = @{@"16.5": @"16.5.0", @"16": @"16.0", @"15.8.3": @"15.8.3"};
    for (NSString *k in order) T(HVersionCompare(k, order[k]) == NSOrderedSame);
    T(HVersionCompare(@"16.10", @"16.9") == NSOrderedDescending && HVersionCompare(@"9.3", @"16") == NSOrderedAscending && HVersionCompare(@"16.5.1", @"16.5") == NSOrderedDescending && HVersionCompare(nil, @"1") == NSOrderedAscending && HVersionCompare(@"x.1", @"0.1") == NSOrderedSame);
    T([ST(jit, l3, HLibMedia | HLibFix, @"16.5") isEqual:@"none"]);      // library missing
    NSDictionary *weaker = HBuildPolicy(@{@"level": @3, @"web_jit": @"baseline"}, 0, w), *off = HBuildPolicy(@{@"enabled": @NO}, 0, w);
    NSDictionary *stronger = HBuildPolicy(@{@"web_jit": @"off"}, 0, w);
    T([ST(jit, weaker, HLibAll, @"16.5") isEqual:@"reduced"] && [ST(jit, off, HLibAll, @"16.5") isEqual:@"none"] && [ST(jit, stronger, HLibAll, @"16.5") isEqual:@"blocked"]);
    NSDictionary *scan = @{@"m": @[@"SCAN_IOC"], @"s": @{@"1": @"detect", @"2": @"detect", @"3": @"detect", @"4": @"blocked"}};
    T([ST(scan, l1, HLibAll, @"16.5") isEqual:@"detect"] && [ST(scan, off, 0, @"16.5") isEqual:@"detect"]);
    // general hardening is said only while the part it names is really off, and traces stay where nothing is
    NSDictionary *hard = @{@"m": @[@"WEB_JIT_OFF", @"SCAN_IOC"], @"s": @{@"1": @"detect", @"2": @"detect", @"3": @"general", @"4": @"general"}};
    NSDictionary *plain = @{@"m": @[@"WEB_JIT_OFF"], @"s": @{@"1": @"none", @"2": @"none", @"3": @"general", @"4": @"general"}};
    T([ST(hard, l1, HLibAll, @"16.5") isEqual:@"detect"] && [ST(hard, l3, HLibAll, @"16.5") isEqual:@"general"] && [ST(hard, l3, HLibMedia, @"16.5") isEqual:@"detect"]);
    T([ST(plain, l1, HLibAll, @"16.5") isEqual:@"none"] && [ST(plain, l3, HLibAll, @"16.5") isEqual:@"general"] && [ST(plain, l3, HLibMedia, @"16.5") isEqual:@"none"] && [ST(plain, off, HLibAll, @"16.5") isEqual:@"none"]);
    // ids without an implementation must never look like protection
    T([ST((@{@"m": @[@"FONT_VERIFY_TTF"], @"s": @{@"1": @"reduced"}}), l1, HLibAll, @"16.5") isEqual:@"none"]);
    T([ST((@{@"m": @[@"MSG_ATTACH_GUARD", @"SCAN_IOC"], @"s": @{@"1": @"blocked"}}), l1, HLibAll, @"16.5") isEqual:@"detect"]);
    // the TLS fix needs its key and its library
    NSDictionary *tls = @{@"m": @[@"NET_TLS_LEAF"], @"s": @{@"1": @"repaired", @"2": @"repaired", @"3": @"repaired", @"4": @"repaired"}}, *noTLS = HBuildPolicy(@{@"net_tls_leaf": @NO}, 0, w);
    T([ST(tls, l1, HLibAll, @"16.5") isEqual:@"repaired"] && [ST(tls, l1, HLibWeb | HLibMedia, @"16.5") isEqual:@"none"] && [ST(tls, noTLS, HLibAll, @"16.5") isEqual:@"none"]);
    // a fix is needed until the first version of the same major that has Apple's own
#define NEED(fixed, os) hisn_fix_needed("", fixed, os)
#define NEED2(since, fixed, os) hisn_fix_needed(since, fixed, os)
    T(NEED("15.8.4 16.7.11", "16.5") && NEED("15.8.4 16.7.11", "16.7.10") && NEED("15.8.4 16.7.11", "15.8") && !NEED("15.8.4 16.7.11", "16.7.11") && !NEED("15.8.4 16.7.11", "16.7.11.1") && !NEED("15.8.4 16.7.11", "15.8.4"));
    T(NEED("26.7.3 27.2.1", "16.5") && NEED("26.7.3 27.2.1", "27.2") && !NEED("26.7.3 27.2.1", "27.2.1") && !NEED("26.7.3 27.2.1", "28.0") && NEED("", "99.9") && NEED("16.5", "") && NEED("16.5", "x") && NEED("17.0", "16.99"));
    // and not before the first vulnerable version
    T(!NEED2("16.4", "16.7.5 17.3", "15.8") && !NEED2("16.4", "16.7.5 17.3", "16.3.1") && NEED2("16.4", "16.7.5 17.3", "16.4") && NEED2("16.4", "16.7.5 17.3", "16.7.4") && !NEED2("16.4", "16.7.5 17.3", "16.7.5") && NEED2("16.4", "16.7.5 17.3", "17.2.1") && !NEED2("16.4", "16.7.5 17.3", "17.3") && NEED2("16.4", "16.7.5 17.3", "?"));
    // patched at level 1, and from level 2 on the whole feature is off
    NSDictionary *color = @{@"m": @[@"WEB_WEBGL_OFF", @"WEB_COLOR"], @"s": @{@"1": @"repaired", @"2": @"blocked", @"3": @"blocked", @"4": @"blocked"}};
    T([ST(color, l1, HLibAll, @"16.5") isEqual:@"repaired"] && [ST(color, l2, HLibAll, @"16.5") isEqual:@"blocked"] && [ST(color, l2, HLibAll & ~HLibWebGL, @"16.5") isEqual:@"repaired"]);
    // AirDrop's switch is one of iOS: without it the setting must not look active
    T([l1[@"airdrop.ask"] isEqual:@"0"] && [l2[@"airdrop.ask"] isEqual:@"1"] && [HMitigationStates(l2, HLibAll, @"16.5")[@"AIRDROP_ASK"] isEqual:@"active"]);
    T([HMitigationStates(l2, HLibAll & ~HLibAirDrop, @"16.5")[@"AIRDROP_ASK"] isEqual:@"preference"] && [HMitigationStates(l1, HLibAll, @"16.5")[@"AIRDROP_ASK"] isEqual:@"setting"]);
    // three WebKit patches also need WebKit's functions
    T([HMitigationStates(l1, HLibAll & ~HLibColor, @"16.5")[@"WEB_COLOR"] isEqual:@"symbols"] && [HMitigationStates(l1, HLibAll & ~HLibColor, @"16.0")[@"WEB_COLOR"] isEqual:@"ios"] && [HMitigationStates(l1, HLibAll, @"16.5")[@"WEB_COLOR"] isEqual:@"active"]);
    T([HMitigationStates(l1, HLibAll & ~HLibHistory, @"15.3")[@"WEB_HISTORY"] isEqual:@"symbols"] && [HMitigationStates(l1, HLibAll & ~HLibHistory, @"16.5")[@"WEB_HISTORY"] isEqual:@"ios"] && [HMitigationStates(l1, HLibAll & ~(HLibAnimation | HLibFix), @"16.4")[@"WEB_ANIMATION"] isEqual:@"library"]);
    T([HMitigationStates(l1, HLibAll, @"16.5")[@"BACKUP_RESTORE_OFF"] isEqual:@"setting"] && [HMitigationStates(l3, HLibAll, @"16.5")[@"BACKUP_RESTORE_OFF"] isEqual:@"active"] && [HMitigationStates(l1, HLibAll, @"26.0.1")[@"BACKUP_FILES"] isEqual:@"active"]);
    T([HMitigationStates(l1, HLibAll, @"18.7.13")[@"NET_TLS_LEAF"] isEqual:@"ios"] && [HMitigationStates(l1, HLibAll, @"18.7.12")[@"NET_TLS_LEAF"] isEqual:@"active"]);
    // from iOS 17.2 on the image allow-list is not Hisn's
    NSDictionary *s3 = @{@"1": @"reduced", @"2": @"reduced", @"3": @"reduced", @"4": @"reduced"}, *types = @{@"m": @[@"IMG_TYPE_ALLOWLIST"], @"s": s3}, *dng = @{@"m": @[@"IMG_TYPE_ALLOWLIST", @"IMG_VERIFY_DNG"], @"s": s3};
    T([ON(l1, HLibAll, @"17.1.2") containsObject:@"IMG_TYPE_ALLOWLIST"] && ![ON(l1, HLibAll, @"17.2") containsObject:@"IMG_TYPE_ALLOWLIST"]);
    T([ST(types, l1, HLibAll, @"17.1") isEqual:@"reduced"] && [ST(types, l1, HLibAll, @"17.2") isEqual:@"none"] && [ST(types, l4, HLibAll, @"18.0") isEqual:@"none"]);
    T([ST(dng, l1, HLibAll, @"17.1") isEqual:@"reduced"] && [ST(dng, l1, HLibAll, @"18.0") isEqual:@"none"]);   // half of what it stands on is missing
    NSDictionary *more = @{@"m": @[@"WEB_WASM_OFF", @"WEB_LDM_NATIVE"], @"s": @{@"1": @"none", @"2": @"none", @"3": @"reduced", @"4": @"blocked"}};
    T([ST(more, l4, HLibAll, @"16.0") isEqual:@"blocked"] && [ST(more, l4, HLibAll, @"15.4.1") isEqual:@"reduced"]); // no Lockdown Mode there: only what level 2 does
    T([ON(l1, HLibWeb, @"18.0") containsObject:@"WEB_PDF_OFF"] && ![ON(l1, HLibMedia, @"16.5") containsObject:@"WEB_PDF_OFF"]);
    T([ON(l3, HLibAll, @"16.5") containsObject:@"WEB_EXTRAS_OFF"] && ![ON(l1, HLibAll, @"16.5") containsObject:@"WEB_EXTRAS_OFF"] && ![ON(l3, HLibMedia, @"16.5") containsObject:@"WEB_EXTRAS_OFF"]);
    NSDictionary *pdf = @{@"m": @[@"WEB_PDF_OFF"], @"s": @{@"1": @"blocked", @"2": @"blocked", @"3": @"blocked", @"4": @"blocked"}}, *only = @{@"m": @[@"WEB_LDM_NATIVE"], @"s": @{@"1": @"none", @"2": @"none", @"3": @"none", @"4": @"reduced"}};
    T([ST(pdf, l1, HLibAll, @"18.0") isEqual:@"blocked"] && [ST(only, l4, HLibAll, @"16.0") isEqual:@"reduced"] && [ST(only, l4, HLibAll, @"15.8.3") isEqual:@"none"] && [ST(only, l3, HLibAll, @"16.0") isEqual:@"none"]);
    // one word for every mitigation says why it does not work
    NSDictionary *why = HMitigationStates(l4, HLibAll & ~(HLibWebGL | HLibLockdown | HLibFix), @"17.4");
    T([why[@"WEB_JIT_OFF"] isEqual:@"active"] && [why[@"WEB_WEBGL_OFF"] isEqual:@"symbols"] && [why[@"WEB_WEBAUDIO_OFF"] isEqual:@"active"] && [why[@"WEB_LDM_NATIVE"] isEqual:@"preference"]);
    T([why[@"NET_TLS_LEAF"] isEqual:@"library"] && [why[@"IMG_TYPE_ALLOWLIST"] isEqual:@"ios"] && [HMitigationStates(l4, HLibAll, @"15.8")[@"WEB_LDM_NATIVE"] isEqual:@"ios"]);
    T([HMitigationStates(l1, HLibAll & ~HLibWebGL, @"17.4")[@"WEB_WEBGL_OFF"] isEqual:@"setting"] && [HMitigationStates(off, HLibAll, @"16.5")[@"WEB_JIT_OFF"] isEqual:@"setting"]);
    T([ON(l1, HLibAll, @"16.5") containsObject:@"WEB_XSLT_OFF"] && [ON(l1, HLibAll, @"16.5") containsObject:@"MSG_RARE_PREVIEW_OFF"]);
    T(!HFunctionsIn(nil, @"16.5") && !HFunctionsIn([@"dsc=X n=18\n1f0 _webGLEnabledKey\n1f0 _webGL2EnabledKey\n" dataUsingEncoding:NSASCIIStringEncoding], @"16.5")); // nothing without the function that sets a value
    // the whole file, as each iOS version has it: names that a version does not need may be missing
    NSString *names = [NSString stringWithContentsOfFile:@HISN_SYMCACHE_C encoding:NSUTF8StringEncoding error:nil];
    HLib (^with)(NSString *, NSString *) = ^(NSString *os, NSString *without) {
        NSMutableString *file = [NSMutableString stringWithString:@"dsc=X n=25\n"];
        for (NSString *part in [names componentsSeparatedByString:@"\""]) {
            BOOL gone = ![part hasPrefix:@"__ZN"];
            for (NSString *g in [without componentsSeparatedByString:@" "]) gone |= g.length && [part containsString:g];
            if (!gone) [file appendFormat:@"1f0 %@\n", part];
        }
        for (NSString *key in @[@"backup.files", @"backup.restore"]) if (![without containsString:key]) [file appendFormat:@"0 %@\n", key];
        return HFunctionsIn([file dataUsingEncoding:NSASCIIStringEncoding], os);
    };
    T(names.length && with(@"16.5", @"") == HLibFunctions && with(@"16.5", @"webGPUEnabledKey loadInSameDocument") == (HLibFunctions & ~HLibHistory));
    T(with(@"15.0", @"webGPUEnabledKey webRTCEncodedTransform updateSettingsGenerated updatePreferencesGenerated setDrawingBufferColorSpace") == (HLibFunctions & ~HLibColor) && !(with(@"15.4", @"webRTCEncodedTransform") & HLibExtras));
    T(!(with(@"16.5", @"webGL2EnabledKey") & HLibWebGL) && with(@"17.0", @"webGL2EnabledKey") & HLibWebGL && !(with(@"17.0", @"webGPUEnabledKey") & HLibWebGL) && with(@"26.0", @"webGL2EnabledKey hyperlinkAuditing") & HLibWebGL);
    T(!(with(@"18.7.1", @"hyperlinkAuditing") & HLibExtras) && with(@"26.0", @"hyperlinkAuditing") & HLibExtras && !(with(@"16.4", @"jsWebAnimation_effect") & HLibAnimation) && !(with(@"17.0", @"setBoolValueForKey") & (HLibWebGL | HLibWebAudio | HLibWebRTC | HLibExtras)));
    T(with(@"16.5", @"backup.files") == (HLibFunctions & ~HLibBackup) && with(@"16.5", @"__ZN backup.files") == HLibRestore);
    T([HMitigationStates(l3, HLibAll & ~HLibBackup, @"16.5")[@"BACKUP_FILES"] isEqual:@"symbols"] && [HMitigationStates(l3, HLibAll & ~HLibBackup, @"16.5")[@"BACKUP_RESTORE_OFF"] isEqual:@"active"] && [HMitigationStates(l3, HLibAll & ~HLibRestore, @"16.5")[@"BACKUP_RESTORE_OFF"] isEqual:@"symbols"]);
    // exclude limit of shared/hisn_policy.c; a list is measured before it is joined
    NSMutableArray *same = [NSMutableArray array];
    for (int i = 0; i < 400000; i++) [same addObject:@"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"];
    clock_t begin = clock();
    T(!HNormalizeValue(@"exclude", same) && clock() - begin < CLOCKS_PER_SEC / 500);
    NSString *id100 = [@"" stringByPaddingToLength:99 withString:@"a" startingAtIndex:0];
    NSMutableArray *ids = [NSMutableArray array];
    for (int i = 0; i < 10; i++) [ids addObject:[id100 stringByAppendingFormat:@"%d", i]]; // 10 * 100 + 9 commas
    T(!HNormalizeValue(@"exclude", ids));
    ids[9] = [@"" stringByPaddingToLength:91 withString:@"b" startingAtIndex:0];
    T([HNormalizeValue(@"exclude", ids) length] == 1000);
    // state texts, as web/HisnWeb.c and media/HisnMedia.c write them
#define P(state, p, web) HStateProblem(p, state, @"16.5", web, YES)
#define PARTIAL(state, p, web, name) ([P(state, p, web) isEqual:@"partial"] && [HStateFailures(p, state, web) isEqual:@[name]])
    NSString *w1 = @"jit=baseline;features=ok;off=0;extras=0;pdf=off;iokit=denied;xslt=off;types=1;hooks=7;policy=file;us=90", *w3 = @"jit=off;features=ok;off=3;extras=8;pdf=off;iokit=denied;xslt=off;types=1;hooks=7;policy=file;us=90";
    NSString *w4 = [w3 stringByReplacingOccurrencesOfString:@"off=3;extras=8" withString:@"off=5;extras=8;shared=off"], *m1 = @"types=1;hooks=7;policy=file;us=9";
#define WITH(state, a, b) [state stringByReplacingOccurrencesOfString:a withString:b]
    T(!P(w1, l1, YES) && !P(w3, l3, YES) && !P(w4, l4, YES) && !P(m1, l1, NO));
    T([P(w1, l3, YES) isEqual:@"outdated"] && [P(w3, l1, YES) isEqual:@"outdated"] && [P(w3, l4, YES) isEqual:@"outdated"] && [HStateProblem(l1, w1, @"16.5", YES, NO) isEqual:@"outdated"]);
    T([P(@"off", l1, YES) isEqual:@"outdated"] && !HStateProblem(l1, @"off", @"16.5", YES, NO) && [P(@"", l1, NO) isEqual:@"outdated"] && !HStateProblem(l1, @"", @"16.5", NO, NO));
    T(PARTIAL(WITH(w1, @"iokit=denied", @"iokit=UNAVAILABLE"), l1, YES, @"iokit") && PARTIAL(WITH(w3, @"xslt=off", @"xslt=UNAVAILABLE"), l3, YES, @"xslt"));
    T(PARTIAL(WITH(w3, @"features=ok", @"features=UNAVAILABLE"), l3, YES, @"features") && PARTIAL(WITH(w3, @"extras=8", @"extras=0"), l3, YES, @"extras") && PARTIAL(WITH(w1, @"pdf=off", @"pdf=UNAVAILABLE"), l1, YES, @"pdf"));
    T(PARTIAL(WITH(m1, @"types=1", @"types=-1"), l1, NO, @"types") && PARTIAL(WITH(m1, @"hooks=7", @"hooks=6"), l1, NO, @"hooks") && PARTIAL(@"types=2;hooks=7;msg=-1;policy=file;us=1", l1, NO, @"msg"));
    T(PARTIAL(WITH(w1, @"policy=file", @"policy=default"), l1, YES, @"policy") && [P(WITH(w1, @"policy=file", @"policy=default"), l4, YES) isEqual:@"partial"]);
    // shared workers are named only with Lockdown Mode for web pages
    T(PARTIAL(WITH(w4, @"shared=off", @"shared=UNAVAILABLE"), l4, YES, @"shared") && [P(WITH(w4, @"shared=off;", @""), l4, YES) isEqual:@"outdated"] && [P(WITH(w3, @"extras=8", @"extras=8;shared=off"), l3, YES) isEqual:@"outdated"]);
    // web fonts are named only in the web processes of Lockdown Mode, so their absence says nothing
    NSString *f4 = WITH(w4, @"shared=off", @"shared=off;fonts=off");
    T(!P(f4, l4, YES) && !P(WITH(f4, @"fonts=off", @"fonts=listed"), l4, YES) && PARTIAL(WITH(f4, @"fonts=off", @"fonts=UNAVAILABLE"), l4, YES, @"fonts"));
    // the policy wants features off, but the page process never read it; fewer extras are normal on other versions
    T([P(WITH(w3, @"off=3;extras=8", @"off=0;extras=0"), l3, YES) isEqual:@"outdated"] && !P(WITH(w3, @"extras=8", @"extras=5"), l3, YES));
    // two switches for WebGL everywhere: from 17.0 one covers both versions and the other WebGPU. MathML has none before 15.4, and the IOKit switch exists in 16.x only
#define AT(state, p, os) HStateProblem(p, state, os, YES, YES)
    T(!AT(w3, l3, @"17.0") && [AT(WITH(w3, @"off=3", @"off=2"), l3, @"17.0") isEqual:@"outdated"] && !AT(w3, l3, @"26.0") && !AT(w4, l4, @"17.0"));
    T(!AT(WITH(w4, @"off=5", @"off=4"), l4, @"15.3") && !AT(w4, l4, @"15.4") && [AT(w4, l4, @"15.3") isEqual:@"outdated"]);
    T(!AT(WITH(w1, @"iokit=denied", @"iokit=system"), l1, @"17.0") && !AT(WITH(WITH(w1, @"iokit=denied", @"iokit=none"), @"pdf=off", @"pdf=none"), l1, @"15.8"));
    T([HMitigationStates(l1, HLibAll, @"15.8")[@"WEB_PDF_OFF"] isEqual:@"ios"] && [HMitigationStates(l1, HLibAll, @"16.0")[@"WEB_PDF_OFF"] isEqual:@"active"]);
    T([HMitigationStates(l1, HLibAll, @"15.8")[@"WEB_SANDBOX_IOKIT"] isEqual:@"ios"] && [HMitigationStates(l1, HLibAll, @"16.0")[@"WEB_SANDBOX_IOKIT"] isEqual:@"active"] && [HMitigationStates(off, 0, @"17.0")[@"WEB_SANDBOX_IOKIT"] isEqual:@"active"]);
    // a setting that was changed after the start
    T([P(w1, HBuildPolicy(@{@"web_sandbox": @NO}, 0, w), YES) isEqual:@"outdated"] && [P(w3, HBuildPolicy(@{@"level": @2, @"web_xslt": @YES}, 0, w), YES) isEqual:@"outdated"]);
    T([P(WITH(w1, @"features=ok", @"features=UNAVAILABLE"), l1, YES) isEqual:@"outdated"] && [P(w3, HBuildPolicy(@{@"level": @2, @"web_extras": @YES}, 0, w), YES) isEqual:@"outdated"]);
    // types=2: the list belongs to iOS or to the app, whatever media.types says
    NSDictionary *noTypes = HBuildPolicy(@{@"media_types": @NO}, 0, w);
    T(!P(@"types=2;hooks=7;msg=2;policy=file;us=1", l1, NO) && !P(@"types=2;hooks=7;msg=2;policy=file;us=1", noTypes, NO) && [P(m1, noTypes, NO) isEqual:@"outdated"] && [P(w1, noTypes, YES) isEqual:@"outdated"] && !P(WITH(WITH(w1, @"pdf=off;", @""), @"types=1", @"types=0"), noTypes, YES) && !P(WITH(w1, @"types=1", @"types=2"), l1, YES));
    T([P(@"types=2;hooks=7;msg=1;policy=file;us=1", l3, NO) isEqual:@"outdated"] && !P(@"types=2;hooks=7;msg=2;policy=file;us=1", l3, NO));
    // a patch that is not needed on later versions still counts on the older ones
    for (NSString *m in @[@"WEB_ANIMATION", @"WEB_HISTORY", @"WEB_COLOR"]) {
        NSDictionary *one = @{@"m": @[m], @"s": @{@"1": @"repaired", @"2": @"repaired", @"3": @"repaired", @"4": @"repaired"}};
        NSString *os = [m isEqual:@"WEB_COLOR"] ? @"16.4" : @"15.1";
        for (NSInteger l = 1; l <= HISN_LEVELS; l++) T([HEffectiveStatus(one, HLevelDefaults(l), HActiveMitigations(HLevelDefaults(l), HLibAll, os)) isEqual:@"repaired"]);
        T([HEffectiveStatus(one, HLevelDefaults(1), HActiveMitigations(HLevelDefaults(1), HLibAll & ~HLibFunctions, os)) isEqual:@"none"]);
    }
    // the compatibility report: no name of an app, nothing that the policy did not change
    NSDictionary *own = HBuildPolicy(@{@"level": @2, @"web_webgl": @YES, @"exclude": @[@"net.secret", @"b.c"]}, 0, w);
    NSMutableDictionary *facts = [@{@"hisn": @"1.0.0", @"os": @"16.5", @"build": @"20F66", @"model": @"iPhone14,7", @"cpu": @"arm64e", @"jailbreak": @"Dopamine=3.0.13", @"state": @"on", @"policy": own, @"installed": @(HLibAll & ~HLibExtras),
        @"missing": @[@"__ZN6WebKit17WebPreferencesKey16webGPUEnabledKeyEv", @"__ZN7WebCoreL23jsKeyframeEffect_targetEPN3JSC14JSGlobalObjectE", @"__ZN7WebCore11FrameLoader18loadInSameDocumentERKN3WTF3URLE", @"odd"], @"services": @0,
        @"fixes": @[@{@"key": @"net.brotli", @"on": @YES, @"covered": @3, @"waiting": @2, @"failed": @1}, @{@"key": @"msg.resend", @"on": @NO, @"covered": @0, @"waiting": @0, @"failed": @0}],
        @"rows": @[@{@"kind": @"web", @"result": @"active", @"problems": @[], @"process": @"secret"}, @{@"kind": @"web", @"result": @"partial", @"problems": @[@"extras"]}, @{@"kind": @"web", @"result": @"active", @"problems": @[]}]} mutableCopy];
    NSArray *lines = HReportLines(facts);
    NSString *all = [lines componentsJoinedByString:@"\n"];
    for (NSString *l in @[@"Hisn report 1", @"ios 16.5 20F66", @"device iPhone14,7 arm64e", @"jailbreak Dopamine=3.0.13", @"state on", @"settings level=2 web.webgl=1 exclude=2", @"missing webGPUEnabledKey jsKeyframeEffect_target FrameLoader.loadInSameDocument odd", @"fixes net.brotli=3/2/1", @"pages active=2 partial=1", @"messages none", @"trouble pages.extras", @"blocked none"]) T([lines containsObject:l]);
    T(![all containsString:@"fix-not-loaded"]);
    T([all containsString:@"not WEB_ANIMATION=ios WEB_EXTRAS_OFF=symbols WEB_HISTORY=ios\n"] && [all containsString:@"WEB_JIT_OPT_OFF"] && ![all containsString:@"WEB_WEBGL_OFF"] && ![all containsString:@"SCAN"] && ![all containsString:@"secret"] && ![all containsString:@"services"]);
    T(![all containsString:@"unapplied"] && ![all containsString:@"higher"] && ![all containsString:@"\napps "]);
    facts[@"services"] = @2; facts[@"unapplied"] = @[@"lock.screen"]; facts[@"policy"] = l1; facts[@"installed"] = @(HLibAll & ~(HLibExtras | HLibWebGL | HLibLockdown));
    facts[@"rows"] = @[@{@"kind": @"app", @"result": @"active", @"problems": @[], @"bundle": @"com.apple.MobileSMS"}, @{@"kind": @"app", @"result": @"outdated", @"problems": @[], @"bundle": @"net.whatsapp.WhatsApp"}];
    lines = HReportLines(facts);
    for (NSString *l in @[@"services old=2", @"unapplied lock.screen", @"higher WEB_EXTRAS_OFF=symbols WEB_WEBGL_OFF=symbols", @"pages none", @"messages active=1", @"apps outdated=1"]) if (![lines containsObject:l]) { fails++; printf("FAIL report line %s\n", l.UTF8String); }
    T(![[lines componentsJoinedByString:@" "] containsString:@"whatsapp"]);
    // where a part failed, what Hisn refused, and a patch that its only program does not have
    facts[@"installed"] = @(HLibAll); facts[@"unapplied"] = @[]; facts[@"services"] = @0;
    NSDictionary *chat = @{@"kind": @"app", @"result": @"partial", @"problems": @[@"types"], @"bundle": @"net.secret.chat", @"rejected_images": @-5, @"process": @"secret"};
    facts[@"rows"] = @[@{@"kind": @"web", @"result": @"partial", @"problems": @[@"features"], @"writable_code_regions": @2, @"rejected_images": @2},
        @{@"kind": @"web", @"result": @"outdated", @"problems": @[], @"writable_code_regions": @3, @"mismatch": @YES},
        @{@"kind": @"web", @"result": @"active", @"problems": @[], @"state": @"jit=off;shared=off;fonts=off;types=1"},
        @{@"kind": @"app", @"result": @"partial", @"problems": @[@"hooks"], @"bundle": @"com.apple.MobileSMS", @"rejected_images": @1, @"state": @"types=1;hooks=0"}, chat,
        @{@"kind": @"app", @"result": @"active", @"problems": @[], @"bundle": @"net.whatsapp.WhatsApp", @"rejected_images": @5000000}];
    NSDictionary *(^patch)(NSString *, BOOL, int, int) = ^(NSString *key, BOOL used, int refused, int without) {
        return @{@"key": key, @"on": @(used), @"covered": @0, @"waiting": @0, @"failed": @0, @"refused": @(refused), @"without": @(without)};
    };
    // what msg.resend and lock.usb refuse is only asked for in an attack: a public report does not say that
    facts[@"fixes"] = @[patch(@"net.tls_leaf", YES, 3, 0), patch(@"web.color", NO, 2, 1), patch(@"msg.resend", YES, 4, 1), patch(@"lock.usb", YES, 5, 2)];
    lines = HReportLines(facts);
    for (NSString *l in @[@"fix-not-loaded msg.resend lock.usb", @"blocked pictures.pages=2 pictures.messages=1 pictures.apps=999999 net.tls_leaf=3",
                          @"trouble apps.types messages.hooks messages.no-image-hook pages.every-web-font-refused pages.features pages.rwx pages.settings-mismatch"])
        if (![lines containsObject:l]) { fails++; printf("FAIL report line %s\n", l.UTF8String); }
    all = [lines componentsJoinedByString:@"\n"];
    T(![all containsString:@"secret"] && ![all containsString:@"whatsapp"] && ![all containsString:@"services-without-fix"]);
    facts[@"bare"] = @[@"apsd", @"nsurlsessiond"];
    T([HReportLines(facts) containsObject:@"services-without-fix apsd nsurlsessiond"]);
    NSPredicate *accepted = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", @"[A-Za-z0-9][A-Za-z0-9 ._,=/+-]{0,1999}"]; // as the reader and Settings accept it
    T([lines filteredArrayUsingPredicate:accepted].count == lines.count);
    // some image hooks are there: only the failed part is named
    facts[@"rows"] = @[@{@"kind": @"web", @"result": @"partial", @"problems": @[@"hooks"], @"state": @"types=1;hooks=6"}];
    T([HReportLines(facts) containsObject:@"trouble pages.hooks"]);
    // before 16.4 and from 17.0 on, no web font is refused this way; a process that could not read the policy has its own JIT
    for (NSString *os in @[@"16.3", @"17.0"]) { facts[@"os"] = os; T(![[HReportLines(facts) componentsJoinedByString:@"\n"] containsString:@"font"]); }
    facts[@"rows"] = @[@{@"kind": @"web", @"result": @"partial", @"problems": @[@"policy"], @"writable_code_regions": @2}];
    facts[@"installed"] = @(HLibAll & ~HLibFix);
    lines = HReportLines(facts);
    T([lines containsObject:@"trouble pages.policy"] && ![[lines componentsJoinedByString:@"\n"] containsString:@"fix-not-loaded"]); // a missing file is already said
    T(![[lines componentsJoinedByString:@"\n"] containsString:@"services-without-fix"]);
    // The range of this package: the list in shared/hisn_support.h, the same rule as tests/compat/reports.py.
    T(HSupportCovers(@"15.0", @"iPhone14,7", @"arm64e") && HSupportCovers(@"17.3.1", @"iPhone16,1", @"arm64e") && !HSupportCovers(@"17.4", @"iPhone13,2", @"arm64e"));
    T(HSupportCovers(@"18.7.1", @"iPhone12,1", @"arm64e") && !HSupportCovers(@"18.7.2", @"iPhone12,1", @"arm64e") && HSupportCovers(@"18.0", @"iPad7,11", @"arm64"));
    T(HSupportCovers(@"26.0", @"iPad8,9", @"arm64e") && !HSupportCovers(@"26.0", @"iPad7,11", @"arm64") && !HSupportCovers(@"26.0", @"iPhone14,7", @"arm64e") && !HSupportCovers(@"26.1", @"iPhone12,1", @"arm64e"));
    T(!HSupportCovers(@"14.8", @"iPhone12,1", @"arm64e") && HSupportCovers(@"18.0", @"arm64", @"arm64e")); // an unknown model: only the version decides
    T(HChipOf(@"iPhone10,3", @"arm64") == HChipA11 && HChipOf(@"iPhone11,2", @"arm64e") == HChipA13 && HChipOf(@"iPad12,1", @"arm64e") == HChipA13 && HChipOf(@"iPad13,1", @"arm64e") == HChipNewer);
    T([HSupportRanges(HChipA11) isEqual:@[@"15.0–18.7.1"]] && [HSupportRanges(HChipA13) isEqual:(@[@"15.0–18.7.1", @"26.0–26.0.1"])] && [HSupportRanges(HChipNewer) isEqual:@[@"15.0–17.3.1"]]);

    // Who confirmed this version, and with which Hisn.
    NSDictionary *(^cell)(NSString *, NSString *, NSString *, BOOL, NSArray *) = ^(NSString *ios, NSString *cpu, NSString *hisn, BOOL confirmed, NSArray *problems) {
        return @{@"ios": ios, @"cpu": cpu, @"hisn": hisn, @"confirmed": @(confirmed), @"problems": problems, @"levels": @[@1, @2]};
    };
    NSMutableDictionary *mine = [cell(@"16.5", @"arm64e", @"1.0.0", YES, @[]) mutableCopy];
    mine[@"developer"] = @"1.0.0";
    NSDictionary *tried = @{@"devices": @[mine, cell(@"16.6", @"arm64e", @"1.0.0", YES, @[]), cell(@"16.7", @"arm64e", @"1.0.0", NO, @[@"x"]), cell(@"17.0", @"arm64e", @"1.0.0", NO, @[]), @5, @{@"ios": @7}]};
    HSupport *(^on)(id, NSString *, NSString *) = ^(id devices, NSString *os, NSString *hisn) { return HSupportOf(devices, os, @"20F66", @"iPhone14,7", @"arm64e", hisn); };
    HSupport *s = on(tried, @"16.5.0", @"1.0.0");
    T(s.state == HSupportTested && s.level == 2 && !s.older && s.chipConfirmed);
    T(on(tried, @"16.6", @"1.0.0").state == HSupportReported);
    T(on(tried, @"16.7", @"1.0.0").state == HSupportProblem && on(tried, @"17.0", @"1.0.0").state == HSupportUnconfirmed);
    s = on(tried, @"16.5", @"1.0.1"); // after a new Hisn the older confirmation stays, named with its version
    T(s.state == HSupportOlder && [s.older isEqual:@"1.0.0"] && s.level == 2);
    T(on(tried, @"16.7", @"1.0.1").state == HSupportUnconfirmed); // a problem of another Hisn is not shown
    NSDictionary *upgrades = @{@"devices": @[cell(@"16.5", @"arm64e", @"1.0.0", YES, @[]), cell(@"16.5", @"arm64e", @"1.0.1", YES, @[]), cell(@"16.5", @"arm64e", @"1.0.2", NO, @[])]};
    T([on(upgrades, @"16.5", @"1.0.2").older isEqual:@"1.0.1"] && on(upgrades, @"16.5", @"1.0.1").state == HSupportReported);
    T(HSupportOf(tried, @"16.5", @"20F66", @"iPhone10,3", @"arm64", @"1.0.0").state == HSupportUnconfirmed && !HSupportOf(tried, @"16.5", @"20F66", @"iPhone10,3", @"arm64", @"1.0.0").chipConfirmed);
    T(HSupportOf(tried, @"17.4", @"21E219", @"iPhone14,7", @"arm64e", @"1.0.0").state == HSupportOutside);
    T(HSupportOf(tried, @"16.5", @"20F5028e", @"iPhone14,7", @"arm64e", @"1.0.0").state == HSupportBeta && HSupportOf(tried, @"16.5", nil, @"iPhone14,7", @"arm64e", @"1.0.0").state == HSupportTested);
    for (id junk in @[@[], @{}, @{@"devices": @5}]) T(on(junk, @"16.5", @"1.0.0").state == HSupportUnconfirmed);
    T(on(nil, @"16.5", @"1.0.0").state == HSupportUnconfirmed && on(@{@"devices": @[@{@"ios": @"16.5", @"cpu": @"arm64e", @"hisn": @"1.0.0", @"confirmed": @YES, @"levels": @7, @"problems": @"x"}]}, @"16.5", @"1.0.0").state == HSupportReported);
    T([HSupportText(on(tried, @"16.5", @"1.0.0")) isEqual:@"confirmed, tested by the developer"] && [HSupportText(on(tried, @"16.5", @"1.0.1")) isEqual:@"confirmed with Hisn 1.0.0, not with this version"]);

    // The developer's test stays when a problem is reported, and both are said.
    NSMutableDictionary *flawed = [mine mutableCopy];
    flawed[@"problems"] = @[@"x"]; flawed[@"confirmed"] = @YES;
    s = on(@{@"devices": @[flawed]}, @"16.5", @"1.0.0");
    T(s.state == HSupportProblem && s.tested && s.level == 2 && !s.confirmed);
    T([HSupportText(s) isEqual:@"tested by the developer, but a problem was reported"]);
    s = on(tried, @"16.7", @"1.0.0");
    T(!s.tested && [HSupportText(s) isEqual:@"a problem was reported"]);
    T([HSupportProblems(@{@"devices": @[flawed]}, HChipNewer, @"1.0.0") isEqual:@[@"16.5"]] && [HSupportConfirmed(@{@"devices": @[flawed]}, HChipNewer, @"1.0.0") isEqual:@[@"16.5"]]);
    T([HSupportProblems(tried, HChipA13, @"1.0.0") isEqual:@[@"16.7"]] && !HSupportProblems(tried, HChipA11, @"1.0.0").count && !HSupportProblems(tried, HChipNewer, @"1.0.1").count);

    // The versions that Supported iOS Versions names, inside the ranges of that chip.
    NSDictionary *many = @{@"devices": @[cell(@"18.0", @"arm64e", @"1.0.1", YES, @[]), cell(@"16.5", @"arm64e", @"1.0.0", YES, @[]), cell(@"16.5", @"arm64e", @"1.0.1", YES, @[]), cell(@"15.8", @"arm64e", @"1.0.0", YES, @[]), cell(@"16.7", @"arm64", @"1.0.1", YES, @[]), cell(@"17.0", @"arm64e", @"1.0.1", NO, @[])]};
    T([HSupportConfirmed(many, HChipNewer, @"1.0.1") isEqual:(@[@"15.8 (Hisn 1.0.0)", @"16.5"])]);
    T([HSupportConfirmed(many, HChipA13, @"1.0.1") isEqual:(@[@"15.8 (Hisn 1.0.0)", @"16.5", @"18.0"])] && [HSupportConfirmed(many, HChipA11, @"1.0.1") isEqual:@[@"16.7"]]);
    T(!HSupportConfirmed(nil, HChipA11, @"1.0.1").count);

    T([HProcessor() hasPrefix:@"arm64"]);
    T(HPathInside(@"/a/b/c", @"/a/b/") && !HPathInside(@"/a/bc", @"/a/b"));
    printf(fails ? "%d test(s) failed\n" : "all tests passed\n", fails);
    return fails != 0;
} }
