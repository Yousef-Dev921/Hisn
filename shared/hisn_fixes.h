// Every fix in HisnFix.dylib, one line each. The library, the policy reader, hisnctl and the Settings page all read this
// list, so a new fix starts here. docs/ADDING_A_FIX.md explains the other steps.
//
// id, name in the state text, setting, mitigation id in db/, first level at which it is on, CVE ("" for a whole group),
// first iOS version with the flaw ("" when 15.0 has it), first version of each major that has Apple's own fix
// (db/tools/test_db.py compares both with the database),
// the only program that has the flaw ("" when there are several).
#pragma once
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>
enum { HISN_FIX_STATE = 512 };   // longest state text that HisnFix.dylib shows to `hisnctl verify`
#define HISN_FIX_LIST(X) \
    X(TLS,    "tls",    "net.tls_leaf", "NET_TLS_LEAF",      1, "CVE-2026-114015", "", "17.7.12 18.7.13 26.7.5 27.3.1", "") \
    X(BROTLI, "brotli", "net.brotli",   "NET_BROTLI",        1, "CVE-2026-111497", "", "26.7.3 27.2.1", "") \
    X(GLYPH,  "glyph",  "text.glyphs",  "TEXT_GLYPHS",       1, "CVE-2026-86950",  "", "18.7.11 26.7.1", "") \
    X(ANIMATION, "animation", "web.animation", "WEB_ANIMATION", 1, "CVE-2023-32373", "", "15.7.6 16.5", "") \
    X(HISTORY, "history", "web.history", "WEB_HISTORY",      1, "CVE-2022-22620",  "", "15.3.1", "") \
    X(COLOR,  "color",  "web.color",    "WEB_COLOR",         1, "CVE-2024-23214",  "16.4", "16.7.5 17.3", "") \
    X(BACKUP, "backup", "backup.files", "BACKUP_FILES",      1, "CVE-2026-145459", "", "27.3.1", "") \
    X(RESEND, "resend", "msg.resend",   "MSG_RESEND",        1, "CVE-2025-43200",  "", "15.8.4 16.7.11 17.7.5 18.3.1", "imagent") \
    X(USB,    "usb",    "lock.usb",     "LOCK_USB",          1, "CVE-2025-24200",  "", "15.8.4 16.7.11 17.7.5 18.3.1", "profiled") \
    X(MODEL,  "model",  "media.models", "MODEL_PREVIEW_OFF", 2, "",                "", "", "") \
    X(RESTORE, "restore", "backup.restore", "BACKUP_RESTORE_OFF", 2, "",           "", "", "BackupAgent2")

typedef enum {
#define X(id, name, key, mitigation, level, cve, since, fixed, program) HISN_FIX_##id,
    HISN_FIX_LIST(X)
#undef X
    HISN_FIX_COUNT
} hisn_fix_id;

static inline bool hisn_read_version(const char **at, long v[4]) {
    char *end;
    memset(v, 0, 4 * sizeof *v);
    for (int i = 0; i < 4; i++) {
        v[i] = strtol(*at, &end, 10);
        if (end == *at) return false;
        *at = end;
        if (*end != '.') return true;
        (*at)++;
    }
    return true;
}

// Is the flaw in this iOS version? A version that cannot be read counts as "yes": every fix looks for the code it needs
// and stays out when that is not there.
static inline bool hisn_fix_needed(const char *since, const char *fixed, const char *os) {
    long have[4], first[4];
    bool newer = !*fixed;
    if (!hisn_read_version(&os, have)) return true;
    if (hisn_read_version(&since, first))
        for (int i = 0; i < 4; i++) if (have[i] != first[i]) { if (have[i] < first[i]) return false; break; }
    while (*fixed && hisn_read_version(&fixed, first)) {
        if (first[0] == have[0]) {
            for (int i = 1; i < 4; i++) if (have[i] != first[i]) return have[i] < first[i];
            return false;
        }
        newer |= first[0] > have[0];   // Apple fixed it only in a later major version
        while (*fixed == ' ') fixed++;
    }
    return newer;
}
