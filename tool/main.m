#import "HUtil.h"
#import <sys/stat.h>

static int usage(void) {
    fputs("hisnctl " HISN_VERSION " - defensive hardening for rootless iOS\n\n"
          "  status [--json]            version, policy, kill switch, installed parts\n"
          "  apply                      validate settings and write the policy\n"
          "  level 1|2|3|4              choose a level and apply it\n"
          "  disable | enable           turn the kill switch on or off\n"
          "  audit [--json] [--all]     known CVEs that this iOS version does not fix\n"
          "  verify [--json]            check that Hisn is active in running web and message apps\n"
          "  report                     how Hisn works on this iPhone, as a short text for the project; nothing is sent\n"
          "  restart [--json]           end paused apps that still have old settings; they start again when opened\n"
          "  check [--json] FILE...     test images and fonts for known malicious structures\n"
          "  scan [--json]              read-only search for known traces of attacks\n"
          "  harden --check|--fix|--undo [--json]   file permissions and SSH risks\n"
          "  cleanup                    undo changes outside Hisn's own files (used on removal)\n"
          "  guard                      turn Hisn off if it keeps crashing at start-up (used by launchd)\n"
          "  respond                    answer a request of the Settings page (used by launchd)\n\n"
          "Exit codes: 0 ok, 1 error, 2 wrong usage, 3 findings\n", stderr);
    return H_USAGE;
}

int main(int argc, char **argv) {
    @autoreleasepool {
        umask(022);
        NSMutableArray<NSString *> *a = [NSMutableArray array];
        for (int i = 1; i < argc; i++) [a addObject:@(argv[i]) ?: @""];
        if (!a.count) return usage();
        NSString *cmd = a[0];
        [a removeObjectAtIndex:0];
        if ([cmd isEqual:@"_mobile"]) return HCmdMobileHelper(a);
        if ([cmd isEqual:@"_symbols"]) return HCmdSymbolsHelper();
        if ([cmd isEqual:@"level"])
            return a.count == 1 && HNormalizeValue(@"level", a[0]) ? HCmdApply(a[0].integerValue) : usage();
        BOOL json = [a containsObject:@"--json"];
        [a removeObject:@"--json"];
        if ([cmd isEqual:@"check"]) return a.count ? HCmdCheck(json, a) : usage();
        if ([cmd isEqual:@"audit"]) {
            BOOL all = [a containsObject:@"--all"];
            [a removeObject:@"--all"];
            return a.count ? usage() : HCmdAudit(json, all);
        }
        if ([cmd isEqual:@"harden"])
            return a.count == 1 && [@[@"--check", @"--fix", @"--undo"] containsObject:a[0]] ? HCmdHarden(a[0], json) : usage();
        if (a.count) return usage();
        if ([cmd isEqual:@"status"]) return HCmdStatus(json);
        if ([cmd isEqual:@"scan"]) return HCmdScan(json);
        if ([cmd isEqual:@"verify"]) return HCmdVerify(json);
        if ([cmd isEqual:@"restart"]) return HCmdRestart(json);
        if (json) return usage();
        if ([cmd isEqual:@"report"]) return HCmdReport();
        if ([cmd isEqual:@"cleanup"]) return HCmdCleanup();
        if ([cmd isEqual:@"guard"]) return HCmdGuard();
        if ([cmd isEqual:@"respond"]) return HCmdRespond();
        if ([cmd isEqual:@"apply"]) return HCmdApply(0);
        if ([cmd isEqual:@"disable"]) return HCmdSwitch(YES);
        if ([cmd isEqual:@"enable"]) return HCmdSwitch(NO);
        return usage();
    }
}
