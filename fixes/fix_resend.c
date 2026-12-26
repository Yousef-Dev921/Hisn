// CVE-2025-43200: iMessage sent a message again that somebody else had written.
//
// When a device cannot decrypt an iMessage, it asks the sender to send it again. The iPhone looked the message up by
// the number in the request and sent it, without checking that it had written the message itself. That was used in the
// attacks with Paragon's Graphite in 2025. Apple's fix in iOS 18.3.1, described by jaybird1291, adds one condition to
// the same method: only a message from this account is sent again. This fix adds the same condition in front of it.
#include "fix.h"
#include <objc/message.h>
#include <objc/runtime.h>
#include <string.h>

typedef void (*retry_fn)(id, SEL, id, id, id, id, bool, bool, bool, id);
static retry_fn orig;

static bool by_somebody_else(id guid) {
    Class c = objc_getClass("IMDMessageStore");
    SEL shared = sel_registerName("sharedInstance"), find = sel_registerName("messageWithGUID:"), mine = sel_registerName("isFromMe");
    if (!guid || !c || !class_getClassMethod(c, shared) || !class_getInstanceMethod(c, find)) return false;
    id message = ((id (*)(id, SEL, id))objc_msgSend)(((id (*)(Class, SEL))objc_msgSend)(c, shared), find, guid);
    if (!message || !class_getInstanceMethod(object_getClass(message), mine)) return false;   // unknown message: the original stops by itself
    return !((bool (*)(id, SEL))objc_msgSend)(message, mine);
}

static void retry(id self, SEL cmd, id guid, id to, id from, id fromID, bool reflection, bool showError, bool cacheError, id account) {
    if (by_somebody_else(guid)) { hisn_fix_refused(HISN_FIX_RESEND); return; }
    orig(self, cmd, guid, to, from, fromID, reflection, showError, cacheError, account);
}

static bool here(void) { return strcmp(hisn_fix_program(), "imagent") == 0; }

static bool install(void) {
    Method m = hisn_fix_method("MessageServiceSession", false, "_reAttemptMessageDeliveryForGUID:toIdentifier:fromIdentifier:fromIDSID:isReflection:shouldShowError:cacheFlushError:imdAccount:", "v68@0:8@16@24@32@40B48B52B56@60");
    // Without these three nobody can tell whose message it is.
    if (!m || !hisn_fix_method("IMDMessageStore", true, "sharedInstance", "@16@0:8") || !hisn_fix_method("IMDMessageStore", false, "messageWithGUID:", "@24@0:8@16") || !hisn_fix_method("IMMessageItem", false, "isFromMe", "B16@0:8")) return false;
    orig = (retry_fn)method_getImplementation(m);
    method_setImplementation(m, (IMP)retry);
    return true;
}

const hisn_fix hisn_fix_RESEND = {"/iMessage.imservice/iMessage", here, install, true};
