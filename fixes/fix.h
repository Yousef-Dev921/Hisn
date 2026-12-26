// What a fix is. Each fix_*.c file defines one, named hisn_fix_ID; HisnFix.c decides when to install it.
#pragma once
#include "../shared/hisn_fixes.h"
#include "../shared/hisn_symcache.h"
#include <objc/runtime.h>
#include <stdbool.h>
#include <string.h>

typedef struct {
    const char *library;     // end of the path of the library with the flaw; the fix waits until it is loaded
    bool (*here)(void);      // is this process concerned? NULL: every process that loads the library
    bool (*install)(void);   // true if the fix is in place; on false nothing may have changed
    bool classes;            // it changes Objective-C methods: on false try again a little later (see HisnFix.c)
} hisn_fix;

#define X(id, name, key, mitigation, first, cve, since, fixed, program) extern const hisn_fix hisn_fix_##id;
HISN_FIX_LIST(X)
#undef X

// Counts something that was refused; `hisnctl verify` shows the number.
void hisn_fix_refused(hisn_fix_id id);
// A private WebKit or WebCore function that can be called or replaced; NULL when `hisnctl apply` did not find it here.
void *hisn_fix_symbol(hisn_sym s);
// Name of the running program, for example "imagent".
const char *hisn_fix_program(void);
// An app, an app extension or a service in a bundle; false for a plain system service such as /usr/libexec/lsd.
bool hisn_fix_in_bundle(void);
// The method of a class (or, with `own`, of the class itself), if it takes the arguments that this project knows. A method
// with other arguments counts as missing: replacing it could break the program.
static inline Method hisn_fix_method(const char *class_name, bool own, const char *name, const char *types) {
    Class c = objc_getClass(class_name);
    Method m = !c ? NULL : own ? class_getClassMethod(c, sel_registerName(name)) : class_getInstanceMethod(c, sel_registerName(name));
    const char *here = m ? method_getTypeEncoding(m) : NULL;
    return here && strcmp(here, types) == 0 ? m : NULL;
}
