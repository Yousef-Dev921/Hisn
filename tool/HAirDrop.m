#import "HUtil.h"
#import <unistd.h>

// AirDrop accepts files from the user's own devices without a question, and sharingd alone decides which sender that is.
// Apple's own switch makes it ask every time. sharingd reads it again for every sender, so nothing has to be restarted.
// A mark stands beside the switch when Hisn set it, and only then Hisn takes it back. Both stay when /var/jb goes with the
// jailbreak, so the next installation still knows.
#define SHARING CFSTR("com.apple.Sharing")
static NSString *const kSwitch = @"DisableAutoAccept", *const kMark = @"com.yousef.hisn.set.DisableAutoAccept";

enum { ASK_NO = 0, ASK_YES = 10, ASK_OURS = 12, ASK_CHANGED = 13 }; // answers of the helper; 1 and what a signal leaves are errors

static id readKey(NSString *key) { // as sharingd reads it
    return CFBridgingRelease(CFPreferencesCopyAppValue((__bridge CFStringRef)key, SHARING));
}
static BOOL writeKeys(BOOL on) { // both at once
    CFPreferencesSetMultiple(on ? (__bridge CFDictionaryRef)@{kSwitch: @YES, kMark: @YES} : NULL, on ? NULL : (__bridge CFArrayRef)@[kSwitch, kMark],
                             SHARING, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    return CFPreferencesSynchronize(SHARING, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
}

static int asks(void) {
    id v = readKey(kSwitch);
    BOOL text = [v isKindOfClass:NSString.class], yes = v && (text || CFGetTypeID((__bridge CFTypeRef)v) == CFBooleanGetTypeID()) && [v boolValue]; // sharingd takes no numbers
    return !yes ? ASK_NO : readKey(kMark) ? ASK_OURS : ASK_YES;
}

int HAirDropHelper(NSString *what) {
    int now = asks();
    if ([what isEqual:@"get"] || now == ASK_YES) return now; // what somebody else set stays
    BOOL on = [what isEqual:@"on"];
    if (!on && now == ASK_NO) return !readKey(kMark) || (writeKeys(NO) && !readKey(kMark)) ? now : 1; // a mark alone would claim what the user sets later
    if (on && now == ASK_OURS) return now;
    return writeKeys(on) && asks() == (on ? ASK_OURS : ASK_NO) ? ASK_CHANGED : 1;
}

BOOL HAirDropAsks(void) {
    int now = geteuid() == H_MOBILE ? asks() : HRunAsMobile("airdrop", "get", -1);
    return now == ASK_YES || now == ASK_OURS;
}

BOOL HSyncAirDrop(BOOL want) {
    int now = HRunAsMobile("airdrop", want ? "on" : "off", -1);
    if (now == ASK_CHANGED) HOut(want ? @"AirDrop: asks before every file, also from your own devices." : @"AirDrop: accepts files from your own devices again, as before Hisn.");
    if (now == ASK_CHANGED || now == ASK_YES || now == (want ? ASK_OURS : ASK_NO)) return YES;
    HErr(@"could not change AirDrop's setting as mobile (code %d)", now);
    return NO;
}
