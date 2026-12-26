// Host test only: ownership changes are recorded in $HISN_LOG instead of done.
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/param.h>
#include <sys/stat.h>
#include <time.h>
#include <unistd.h>
static inline int t_fchown(int fd, uid_t u, gid_t g) {
    char p[MAXPATHLEN] = "?"; FILE *f = fopen(getenv("HISN_LOG") ?: "/dev/null", "a");
    (void)g; fcntl(fd, F_GETPATH, p);
    if (f) { fprintf(f, "%u %s\n", u, strrchr(p, '/') + 1); fclose(f); }
    if (getenv("HISN_SWAP") && !u && !strcmp(strrchr(p, '/') + 1, getenv("HISN_SWAP"))) truncate(p, 0); // another process writes to it just before root becomes its owner
    return 0;
}
// Keeps every version of a file that is put in place, to see the order.
static inline int t_rename(const char *from, const char *to) {
    char p[MAXPATHLEN];
    if (!access(HISN_VERSIONS "/on", F_OK)) { snprintf(p, sizeof p, HISN_VERSIONS "/%020llu", clock_gettime_nsec_np(CLOCK_REALTIME)); link(from, p); }
    return rename(from, to);
}
#define rename(from, to) t_rename(from, to)
#define fchown t_fchown
#define geteuid() 0
#define lchown(path, u, g) 0
