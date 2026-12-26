// CVE-2023-32373: a page could remove an element while WebKit was still writing an animation's result into it.
//
// WebAnimation::commitStyles used the animation's effect and the effect's target through plain pointers, and what it does
// in between can run code of the page. Apple's fix (WebKit commit 85fd2302d16a, iOS 16.5) keeps both alive for the
// duration of the call. From outside it takes two steps:
//  - The effect: ask for its JavaScript object and keep that on the stack, where the garbage collector looks. The effect
//    then lives at least as long.
//  - The target: only setting `effect.target` can remove it from its effect. For this one effect, that does nothing while
//    the call runs. A script can start a second call inside the first, so there is a list.
// WebKit's function that returns the effect does not check what it is given, so WebKit's own check for animations comes first.
#include "fix.h"
#include <dlfcn.h>
#include <stdint.h>
#include <string.h>
#include <substrate.h>

typedef uint64_t value;            // a JavaScript value; 0 means that an exception is waiting
enum { JS_NULL = 2, THIS = 5 };    // position of `this` in JavaScriptCore's call frame, the same in all versions with the flaw
static value (*orig)(void *global, value *frame);
static bool (*orig_set_target)(void *global, value effect, value target, void *name);
static value (*get_effect)(void *global, value animation, void *name);
static void *(*to_animation)(const void *vm, value v);   // NULL if the value is not an animation
static const void *(*vm_of)(const void *global);         // part of JavaScriptCore's public interface
typedef struct running { volatile value effect; struct running *before; } running;
static __thread running *now;            // the calls that this thread is in

static value commit_styles(void *global, value *frame) {
    running call = { JS_NULL, now };   // on the stack, as said above
    if (to_animation(vm_of(global), frame[THIS])) call.effect = get_effect(global, frame[THIS], NULL);
    if (!call.effect) return 0;
    now = &call;
    value result = orig(global, frame);
    now = call.before;
    return result;
}

static bool set_target(void *global, value effect, value target, void *name) {
    const running *r = now;
    while (r && r->effect != effect) r = r->before;
    if (!r) return orig_set_target(global, effect, target, name);
    hisn_fix_refused(HISN_FIX_ANIMATION);
    return true;
}

static bool here(void) { return strncmp(hisn_fix_program(), "com.apple.WebKit.WebContent", 27) == 0; }

static bool install(void) {
    void *commit = hisn_fix_symbol(HISN_SYM_COMMIT_STYLES), *target = hisn_fix_symbol(HISN_SYM_SET_TARGET);
    get_effect = (__typeof__(get_effect))hisn_fix_symbol(HISN_SYM_GET_EFFECT);
    to_animation = (__typeof__(to_animation))hisn_fix_symbol(HISN_SYM_TO_ANIMATION);
    vm_of = (__typeof__(vm_of))dlsym(RTLD_DEFAULT, "JSContextGetGroup");
    if (!commit || !target || !get_effect || !to_animation || !vm_of) return false;
    MSHookFunction(target, (void *)set_target, (void **)&orig_set_target);
    if (orig_set_target) MSHookFunction(commit, (void *)commit_styles, (void **)&orig);
    return orig != NULL;
}

const hisn_fix hisn_fix_ANIMATION = {"/WebCore.framework/WebCore", here, install, false};
