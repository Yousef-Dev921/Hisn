#include "hisn_policy.h"
#include <fcntl.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

void hisn_policy_defaults(hisn_policy *p, int level) {
    if (level < 1) level = 1;
    if (level > HISN_LEVELS) level = HISN_LEVELS;
    memset(p, 0, sizeof *p);
    p->enabled = true;
    p->level = level;
    p->web_jit = level < 3 ? HISN_JIT_BASELINE : HISN_JIT_OFF;
    p->web_webgl = p->web_webaudio = p->web_extras = level == 1;
    p->web_webrtc = p->web_mathml = level < 4;
    p->web_native_lockdown = level >= 4;
    p->media_types = p->media_verify = p->web_sandbox = true;
#define X(id, name, key, mitigation, first, cve, since, fixed, program) p->fix[HISN_FIX_##id] = level >= first;
    HISN_FIX_LIST(X)
#undef X
}

static bool eq(const char *s, size_t n, const char *lit) { return strlen(lit) == n && memcmp(s, lit, n) == 0; }

static void set_bool(bool *dst, const char *v, size_t n) {
    if (n == 1 && (v[0] == '0' || v[0] == '1')) *dst = v[0] == '1';
}

static void each_line(hisn_policy *p, const char *t, size_t len, bool level_pass) {
    size_t i = 0;
    while (i < len) {
        size_t s = i;
        while (i < len && t[i] != '\n') i++;
        size_t e = i++;
        while (e > s && (t[e - 1] == '\r' || t[e - 1] == ' ')) e--;
        if (e == s || t[s] == '#') continue;
        const char *q = memchr(t + s, '=', e - s);
        if (!q) continue;
        const char *k = t + s, *v = q + 1;
        size_t kn = (size_t)(q - k), vn = (size_t)(t + e - v);
        if (level_pass) {
            if (eq(k, kn, "level") && vn == 1 && v[0] >= '1' && v[0] < '1' + HISN_LEVELS) hisn_policy_defaults(p, v[0] - '0');
            continue;
        }
        if (eq(k, kn, "enabled")) set_bool(&p->enabled, v, vn);
        else if (eq(k, kn, "web.jit")) {
            if (eq(v, vn, "full")) p->web_jit = HISN_JIT_FULL;
            else if (eq(v, vn, "baseline")) p->web_jit = HISN_JIT_BASELINE;
            else if (eq(v, vn, "off")) p->web_jit = HISN_JIT_OFF;
        }
        else if (eq(k, kn, "web.webgl")) set_bool(&p->web_webgl, v, vn);
        else if (eq(k, kn, "web.webaudio")) set_bool(&p->web_webaudio, v, vn);
        else if (eq(k, kn, "web.webrtc")) set_bool(&p->web_webrtc, v, vn);
        else if (eq(k, kn, "web.mathml")) set_bool(&p->web_mathml, v, vn);
        else if (eq(k, kn, "web.xslt")) set_bool(&p->web_xslt, v, vn);
        else if (eq(k, kn, "web.extras")) set_bool(&p->web_extras, v, vn);
        else if (eq(k, kn, "web.sandbox")) set_bool(&p->web_sandbox, v, vn);
        else if (eq(k, kn, "web.native_lockdown")) set_bool(&p->web_native_lockdown, v, vn);
        else if (eq(k, kn, "media.types")) set_bool(&p->media_types, v, vn);
        else if (eq(k, kn, "media.verify")) set_bool(&p->media_verify, v, vn);
        else if (eq(k, kn, "msg.rare_previews")) set_bool(&p->msg_rare, v, vn);
#define X(id, name, key, mitigation, first, cve, since, fixed, program) else if (eq(k, kn, key)) set_bool(&p->fix[HISN_FIX_##id], v, vn);
        HISN_FIX_LIST(X)
#undef X
        else if (eq(k, kn, "exclude") && vn > 0 && vn + 3 < sizeof p->exclude) {
            p->exclude[0] = ',';
            memcpy(p->exclude + 1, v, vn);
            p->exclude[vn + 1] = ',';
            p->exclude[vn + 2] = 0;
        }
    }
}

void hisn_policy_parse(hisn_policy *p, const char *text, size_t len) {
    each_line(p, text, len, true);    // the level resets defaults, so it goes first wherever it is in the file
    each_line(p, text, len, false);
}

bool hisn_policy_load(hisn_policy *p) {
    hisn_policy_defaults(p, 1);
    if (access(HISN_KILL_PATH, F_OK) == 0) { p->enabled = false; return false; }
    int fd = open(HISN_POLICY_PATH, O_RDONLY | O_CLOEXEC | O_NOFOLLOW);
    if (fd < 0) return true;
    struct stat st;
    char buf[8192];
    // Trust only a root-owned file that no other user can write.
    if (fstat(fd, &st) == 0 && S_ISREG(st.st_mode) && st.st_uid == 0 && !(st.st_mode & (S_IWGRP | S_IWOTH))) {
        ssize_t n = read(fd, buf, sizeof buf);
        if (n > 0) { hisn_policy_parse(p, buf, (size_t)n); p->from_file = true; }
    }
    close(fd);
    return p->enabled;
}

bool hisn_policy_excluded(const hisn_policy *p, const char *bundle_id) {
    if (!bundle_id || !*bundle_id || !p->exclude[0]) return false;
    size_t n = strlen(bundle_id);
    for (const char *s = p->exclude; (s = strstr(s, bundle_id)); s++)
        if (s > p->exclude && s[-1] == ',' && s[n] == ',') return true;
    return false;
}
