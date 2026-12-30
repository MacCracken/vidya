// Run one program: print its time (ms), peak memory (KB) and wait status. vfork, so that the memory read is
// the program's own and not that of the process that starts it.
#define _GNU_SOURCE
#include <fcntl.h>
#include <stdio.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
int main(int c, char **v) {
    struct timespec a, b; struct rusage u; int st;
    int null = open("/dev/null", O_WRONLY);
    clock_gettime(CLOCK_MONOTONIC, &a);
    pid_t p = vfork();
    if (!p) { dup2(null, 1); dup2(null, 2); execv(v[1], v + 1); _exit(127); }
    wait4(p, &st, 0, &u);
    clock_gettime(CLOCK_MONOTONIC, &b);
    printf("%.4f %ld %d\n", (b.tv_sec - a.tv_sec) * 1e3 + (b.tv_nsec - a.tv_nsec) / 1e6, u.ru_maxrss, st);
}
