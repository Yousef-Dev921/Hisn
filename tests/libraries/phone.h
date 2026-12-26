// What the libraries ask of iOS, answered by the test: the settings, the version, functions that the Mac may not have, and
// the hooking library.
#pragma once
#include "check.h"
#include <dlfcn.h>
#include <stdbool.h>
#include <stdlib.h>

#define hisn_policy_load load_from_file   // tested in policy.c
#define set_bool parse_bool               // HisnWeb.c has another one
#include "../../shared/hisn_policy.c"
#undef hisn_policy_load
#undef set_bool
static hisn_policy given;
bool hisn_policy_load(hisn_policy *p) { *p = given; return p->enabled; }

static double ios = 16.5;
#define __builtin_available(version, rest) (ios >= atof(&#version[4]))   // "iOS 17.0"

typedef struct { const char *name; void *fn; } answer;
static const answer *answers;   // instead of the system's own; ends with a name that is NULL
static inline void *t_dlsym(void *h, const char *name) {
    for (int i = 0; answers && answers[i].name; i++) if (!strcmp(name, answers[i].name)) return answers[i].fn;
    return dlsym(h, name);
}
#define dlsym t_dlsym

static struct { void *from, *to; } hooks[32];
static int hook_count, hooks_fail_from = 99;   // from this one on the hooking library does nothing
void MSHookFunction(void *symbol, void *replace, void **result) {
    if (hook_count >= hooks_fail_from) return;
    hooks[hook_count].from = symbol; hooks[hook_count++].to = replace;
    *result = symbol;
}
static inline void *replaced(void *symbol) { for (int i = hook_count - 1; i >= 0; i--) if (hooks[i].from == symbol) return hooks[i].to; return NULL; }
