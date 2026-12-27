#import "HUtil.h"
#import <sys/stat.h>

static void printUsage(FILE *f) {
    fputs("hisnctl " HISN_VERSION " - patches and mitigations for known iOS vulnerabilities\n\n"
          "  status [--json]            version, settings, kill switch, installed components\n"
          "  apply                      validate the settings and write policy.conf\n"
          "  level 1|2|3|4              set the protection level\n"
          "  disable | enable           turn Hisn off or on (kill switch)\n"
          "  audit [--json] [--all]     known CVEs that are not fixed in this iOS version\n"
          "  verify [--json]            check that Hisn is active in open apps\n"
          "  report                     print a compatibility report for this device (sends nothing)\n"
          "  restart [--json]           close suspended apps that still use old settings\n"
          "  check [--json] FILE...     check WebP, TIFF, DNG and font files for known malicious structures\n"
          "  scan [--json]              search for traces of known exploit chains (read-only)\n"
          "  harden --check|--fix|--undo [--json]   check or fix file permissions, report password, SSH and debug server risks\n"
          "  cleanup                    undo changes outside Hisn's own files (used on removal)\n"
          "  guard                      turn Hisn off after repeated crashes at startup (used by launchd)\n"
          "  respond                    answer a request from Settings (used by launchd)\n"
          "  help, --help, -h           print this text\n"
          "  version, --version         print the version\n\n"
          "status, audit, check, help and version work without root; the other commands need sudo.\n"
          "Exit codes: 0 ok, 1 error, 2 wrong usage, 3 findings\n", f);
}

static int usage(void) {
    printUsage(stderr);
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
        if (!a.count && [@[@"help", @"--help", @"-h"] containsObject:cmd]) { printUsage(stdout); return H_OK; }
        if (!a.count && [@[@"version", @"--version"] containsObject:cmd]) { puts("hisnctl " HISN_VERSION); return H_OK; }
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
