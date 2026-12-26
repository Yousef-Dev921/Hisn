// Hisn policy reader. Plain C, no Foundation: it runs very early in WebContent.
#pragma once
#include "hisn_fixes.h"
#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>

#define HISN_DIR          "/var/jb/etc/hisn"
#ifndef HISN_POLICY_PATH   // tests/device/fixes builds a copy with another path
#define HISN_POLICY_PATH  HISN_DIR "/policy.conf"
#endif
#define HISN_KILL_PATH    HISN_DIR "/disabled"
#define HISN_SYMS_PATH    HISN_DIR "/symbols.conf"
#define HISN_SYMS_MAX     8192   // longest file, with the final zero

#define HISN_LEVELS 4         // 1 nothing to notice, 2 rare web features stop, 3 web apps slower, 4 websites look simpler

typedef enum { HISN_JIT_FULL = 0, HISN_JIT_BASELINE = 1, HISN_JIT_OFF = 2 } hisn_jit_mode;

typedef struct {
    bool enabled;
    int level;                 // 1..HISN_LEVELS
    hisn_jit_mode web_jit;
    bool web_webgl, web_webaudio, web_webrtc, web_mathml, web_xslt;   // true = feature stays available
    bool web_sandbox;          // WebKit's own sandbox switch: no IOKit from WebContent
    bool web_native_lockdown;
    bool media_types, media_verify;
    bool msg_rare;             // automatic iMessage previews of passes, watch faces and orders stay available
    bool web_extras;           // rarely used web features: link pings, speech input, 3D previews...
    bool from_file;            // false: policy.conf could not be used, these are the level 1 defaults
    bool fix[HISN_FIX_COUNT];  // repairs of system libraries, see hisn_fixes.h
    char exclude[1024];        // ",com.a,com.b,"
} hisn_policy;

// Built-in defaults for a level (values outside 1..HISN_LEVELS are clamped).
void hisn_policy_defaults(hisn_policy *p, int level);
// Parses text; unknown keys and invalid values are ignored, so a damaged file can only fall back to defaults.
void hisn_policy_parse(hisn_policy *p, const char *text, size_t len);
// Reads the kill switch and policy file. Always leaves *p usable. Returns false if everything must stay off.
bool hisn_policy_load(hisn_policy *p);
bool hisn_policy_excluded(const hisn_policy *p, const char *bundle_id);
