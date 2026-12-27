// CVE-2025-24200: a USB accessory could switch off USB Restricted Mode while the iPhone is locked.
//
// USB Restricted Mode ("Accessories" in Settings > Face ID & Passcode) cuts the data lines of the port on a locked
// iPhone, which blocks passcode-guessing devices. The settings daemon `profiled` changed it for any caller with
// the right to change settings, without asking whether the iPhone is locked. Apple's fix in iOS 18.3.1, described by
// Quarkslab, rejects the change in the same method while the iPhone is locked. This patch does the same; what Apple's
// fix changes in Accessibility is not mirrored. Changing the setting in the Settings app is not affected, because the
// iPhone is unlocked then.
#include "fix.h"
#include <CoreFoundation/CoreFoundation.h>
#include <Block.h>
#include <dlfcn.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <string.h>

typedef void (*set_fn)(id, SEL, CFDictionaryRef, id, bool, bool, id, id, id);
static set_fn orig;

static bool changes_usb(CFTypeRef byType) {
    if (!byType || CFGetTypeID(byType) != CFDictionaryGetTypeID()) return false;
    CFTypeRef yesNo = CFDictionaryGetValue(byType, CFSTR("restrictedBool"));   // the settings that are on or off
    return yesNo && CFGetTypeID(yesNo) == CFDictionaryGetTypeID() && CFDictionaryContainsKey(yesNo, CFSTR("allowUSBRestrictedMode"));
}

static bool locked(void) {
    Class c = objc_getClass("MCPasscodeManager");
    SEL shared = sel_registerName("sharedManager"), ask = sel_registerName("isDeviceLocked");
    if (!c || !class_getClassMethod(c, shared) || !class_getInstanceMethod(c, ask)) return false;
    id m = ((id (*)(Class, SEL))objc_msgSend)(c, shared);
    return m && ((bool (*)(id, SEL))objc_msgSend)(m, ask);
}

static void set_parameters(id self, SEL cmd, CFDictionaryRef byType, id uuid, bool system, bool user, id passcode, id credentials, id completion) {
    if (!changes_usb(byType) || !locked()) { orig(self, cmd, byType, uuid, system, user, passcode, credentials, completion); return; }
    hisn_fix_refused(HISN_FIX_USB);
    if (!completion) return;
    CFErrorRef e = CFErrorCreate(NULL, CFSTR("MCSettingsErrorDomain"), 28006, NULL);   // the domain and number Apple's fix uses
    ((void (^)(CFErrorRef))completion)(e);
    if (e) CFRelease(e);
}

static bool here(void) { return strcmp(hisn_fix_program(), "profiled") == 0; }

static bool install(void) {
    Method m = hisn_fix_method("MCProfileServicer", false, "setParametersForSettingsByType:configurationUUID:toSystem:user:passcode:credentialSet:completion:", "v64@0:8@16@24B32B36@40@48@?56");
    // Both are needed to find out whether the device is locked.
    if (!m || !hisn_fix_method("MCPasscodeManager", true, "sharedManager", "@16@0:8") || !hisn_fix_method("MCPasscodeManager", false, "isDeviceLocked", "B16@0:8")) return false;
    orig = (set_fn)method_getImplementation(m);
    method_setImplementation(m, (IMP)set_parameters);
    return true;
}

const hisn_fix hisn_fix_USB = {"/ManagedConfiguration.framework/ManagedConfiguration", here, install, true};
