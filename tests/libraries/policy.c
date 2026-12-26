// hisn_policy_load(): which files are believed. The real source with other paths, and an owner that the test chooses.
#include "../../shared/hisn_policy.h"
#include "check.h"
#include <stdlib.h>
#include <sys/stat.h>
#include <unistd.h>

static char policy[256], other[256], kill_switch[256];
static uid_t owner;   // what the files seem to belong to
static int t_fstat(int fd, struct stat *st) { int r = fstat(fd, st); st->st_uid = owner; return r; }
#undef HISN_POLICY_PATH
#undef HISN_KILL_PATH
#define HISN_POLICY_PATH policy
#define HISN_KILL_PATH kill_switch
#define fstat t_fstat
#include "../../shared/hisn_policy.c"
#undef fstat

static void save(const char *path, const void *text, size_t n, mode_t mode) {
    unlink(path);
    FILE *f = fopen(path, "w");
    if (!f || fwrite(text, 1, n, f) != n || fclose(f) || chmod(path, mode)) abort();
}
static void put(const char *text, mode_t mode) { save(policy, text, strlen(text), mode); }

static bool defaults(const hisn_policy *p) {   // exactly level 1, and nothing from the file
    hisn_policy d;
    hisn_policy_defaults(&d, 1);
    return !memcmp(p, &d, sizeof d);
}

int main(int c, char **v) {   // FOLDER
    if (c != 2) return 2;
    char dir[200];
    snprintf(dir, sizeof dir, "%s/policy.XXXXXX", v[1]);
    if (!mkdtemp(dir)) abort();
    snprintf(policy, sizeof policy, "%s/policy.conf", dir); snprintf(other, sizeof other, "%s/other", dir); snprintf(kill_switch, sizeof kill_switch, "%s/disabled", dir);
    static const char text[] = "version=1\nlevel=4\nweb.webrtc=1\nnet.brotli=0\nexclude=com.a\n";
    hisn_policy p;
    CHECK(hisn_policy_load(&p) && defaults(&p));   // no file
    put(text, 0644);
    CHECK(hisn_policy_load(&p) && p.from_file && p.level == 4 && p.web_jit == HISN_JIT_OFF && p.web_native_lockdown && p.web_webrtc && !p.fix[HISN_FIX_BROTLI] && p.fix[HISN_FIX_TLS] && hisn_policy_excluded(&p, "com.a"));
    owner = 501; CHECK(hisn_policy_load(&p) && defaults(&p)); owner = 0;   // owned by another user
    put(text, 0664); CHECK(hisn_policy_load(&p) && defaults(&p));   // others may write to it
    put(text, 0646); CHECK(hisn_policy_load(&p) && defaults(&p));
    save(other, text, sizeof text - 1, 0644); unlink(policy);
    CHECK(!symlink(other, policy) && hisn_policy_load(&p) && defaults(&p));
    unlink(policy); CHECK(!mkdir(policy, 0755) && hisn_policy_load(&p) && defaults(&p)); rmdir(policy);
    put("", 0644); CHECK(hisn_policy_load(&p) && defaults(&p));
    // damaged: what can be read counts, the rest stays as in level 1
    put("level=9\nweb.jit=fast\nmedia.verify=no\nnet.tls_leaf\n=1\nweb.webgl=0", 0644);
    CHECK(hisn_policy_load(&p) && p.from_file && p.level == 1 && p.web_jit == HISN_JIT_BASELINE && p.media_verify && p.fix[HISN_FIX_TLS] && !p.web_webgl);
    static unsigned char noise[20000];
    for (int i = 0; i < 200; i++) { arc4random_buf(noise, sizeof noise); save(policy, noise, sizeof noise, 0644); hisn_policy_load(&p); CHECK(p.level >= 1 && p.level <= HISN_LEVELS); }
    // off in Settings, and off with the kill switch, which counts even when there is no good file
    put("level=2\nenabled=0\n", 0644); CHECK(!hisn_policy_load(&p) && !p.enabled && p.from_file);
    put(text, 0644); save(kill_switch, "", 0, 0644);
    CHECK(!hisn_policy_load(&p) && !p.enabled); unlink(policy); CHECK(!hisn_policy_load(&p) && !p.enabled);
    unlink(kill_switch); put(text, 0644); CHECK(hisn_policy_load(&p) && p.level == 4);
    unlink(policy); unlink(other); rmdir(dir);
    return finish("policy file");
}
