// Several vulnerabilities let a modified backup write to places outside of it while a computer restores it: CVE-2024-44252,
// CVE-2024-44258, CVE-2024-54525, CVE-2025-24104 and CVE-2025-43537. Known tools for installing TrollStore use the same way.
//
// Restoring from a computer starts with one message. This patch answers it with an error before anything is read, so the
// computer shows that the restore failed. Making backups is not affected.
#include "fix.h"
#include <CoreFoundation/CoreFoundation.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <string.h>

static void refuse(id self, SEL cmd, id message) {
    (void)cmd; (void)message;
    hisn_fix_refused(HISN_FIX_RESTORE);
    const void *key = kCFErrorLocalizedDescriptionKey, *text = CFSTR("Hisn does not allow a backup to be restored from a computer. You can change this in Settings > Hisn > Advanced.");
    CFErrorRef e = CFErrorCreateWithUserInfoKeysAndValues(NULL, CFSTR("MBErrorDomain"), 1, &key, &text, 1);
    ((void (*)(id, SEL, CFErrorRef))objc_msgSend)(self, sel_registerName("_sendResponseMessageWithError:"), e);
    if (e) CFRelease(e);
}

static bool here(void) { return strcmp(hisn_fix_program(), "BackupAgent2") == 0; }

static bool install(void) {
    Method m = hisn_fix_method("MBDeviceManager", false, "_handleRestoreMessage:", "v24@0:8@16");
    if (!m || !hisn_fix_method("MBDeviceManager", false, "_sendResponseMessageWithError:", "v24@0:8@16")) return false;
    method_setImplementation(m, (IMP)refuse);
    return true;
}

const hisn_fix hisn_fix_RESTORE = {"/CoreFoundation.framework/CoreFoundation", here, install, true};
