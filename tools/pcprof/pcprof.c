/* Tiny wall-clock sampling profiler of the MAIN thread for devices without perf: LD_PRELOAD=libpcprof.so
 *
 * A helper thread signals the main thread every 5 ms; the handler records the PC, LR and a conservative stack scan
 * (plain memory reads, no unwinder: unwinding inside a signal handler can deadlock).
 * Because it is wall-clock, time the main thread spends blocked (waiting on the GPU driver, vsync, locks) is sampled
 * too, which CPU-time profilers cannot show.
 *
 * SIGUSR1 clears the samples (do it when the interesting scene is on screen); every 8 s the samples are written to
 * $PCPROF_OUT (default /tmp/pcprof.txt): one line per sample, "module+offset" frames, innermost first.
 * Symbolise on the host against the matching binaries. A measurement aid, not for shipping. */
#define _GNU_SOURCE
#include <execinfo.h>
#include <pthread.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/syscall.h>
#include <time.h>
#include <ucontext.h>
#include <unistd.h>

#define MAXS 20000
#define DEPTH 28
static void *stacks[MAXS][DEPTH];
static unsigned short depth_of[MAXS];
static volatile unsigned n;
static pid_t main_tid;
extern void *__libc_stack_end;
static unsigned long fso_lo, fso_hi;   /* text range of the main executable */
#define NF 8
static void *fsof[MAXS][NF];           /* conservative stack scan: code addresses of the executable found on the stack */

static void on_prof(int sig, siginfo_t *si, void *ctx)
{
    (void)sig; (void)si;
    ucontext_t *uc = ctx;
    unsigned i = n;
    if (i < MAXS) {
        /* Only async-signal-safe work here: no unwinder (it takes locks and can deadlock the interrupted thread).
         * Record the interrupted PC and the link register, then scan the stack for return addresses. */
        stacks[i][0] = (void *)uc->uc_mcontext.pc;
        stacks[i][1] = (void *)uc->uc_mcontext.regs[30];
        depth_of[i] = 2;
        /* libmali has no usable unwind info past its own frames, so also scan the stack for return addresses
         * into the executable: the nearest ones are the game code that made the (blocking) call. */
        unsigned long *p = (unsigned long *)(uc->uc_mcontext.sp & ~7UL);
        unsigned long *top = (unsigned long *)__libc_stack_end; /* never read past the top of the main stack */
        int nf = 0;
        for (int w = 0; w < 6000 && p + w < top && nf < NF; w++) {
            unsigned long v = p[w];
            if (v >= fso_lo && v < fso_hi) fsof[i][nf++] = (void *)v;
        }
        for (; nf < NF; nf++) fsof[i][nf] = 0;
        n = i + 1;
    }
}

static void on_reset(int sig) { (void)sig; n = 0; }

static void dump(void)
{
    const char *out = getenv("PCPROF_OUT");
    FILE *f = fopen(out ? out : "/tmp/pcprof.txt", "w");
    if (!f) return;
    struct { unsigned long lo, hi, off; char path[200]; } maps[400];
    int nm = 0;
    char line[400];
    FILE *m = fopen("/proc/self/maps", "r");
    while (m && fgets(line, sizeof line, m) && nm < 400) {
        unsigned long lo, hi, off; char perms[8], path[200] = "";
        if (sscanf(line, "%lx-%lx %7s %lx %*s %*s %199s", &lo, &hi, perms, &off, path) >= 4 && perms[2] == 'x' && path[0] == '/') {
            maps[nm].lo = lo; maps[nm].hi = hi; maps[nm].off = off;
            strcpy(maps[nm].path, path); nm++;
        }
    }
    if (m) fclose(m);
    unsigned total = n;
    fprintf(f, "# samples=%u\n", total);
    for (unsigned i = 0; i < total; i++) {
        for (int d = 0; d < depth_of[i]; d++) {
            unsigned long pc = (unsigned long)stacks[i][d];
            int k, found = 0;
            for (k = 0; k < nm; k++)
                if (pc >= maps[k].lo && pc < maps[k].hi) { fprintf(f, "%s+%lx ", maps[k].path, pc - maps[k].lo + maps[k].off); found = 1; break; }
            if (!found) fprintf(f, "?+%lx ", pc);
        }
        fputs("| ", f);
        for (int d = 0; d < NF && fsof[i][d]; d++) fprintf(f, "fs2_open+%lx ", (unsigned long)fsof[i][d] - fso_lo);
        fputc('\n', f);
    }
    fclose(f);
}

static void *sampler(void *arg)
{
    (void)arg;
    sigset_t s; sigfillset(&s); pthread_sigmask(SIG_BLOCK, &s, NULL);
    struct timespec ts = {0, 5000000};
    unsigned tick = 0;
    for (;;) {
        nanosleep(&ts, NULL);
        syscall(SYS_tgkill, getpid(), main_tid, SIGPROF);
        if (++tick % 1600 == 0) dump(); /* ~8 s */
    }
    return NULL;
}

__attribute__((constructor)) static void init(void)
{
    main_tid = (pid_t)syscall(SYS_gettid);
    void *warm[4]; backtrace(warm, 4); /* load libgcc now, not inside a signal handler */
    struct sigaction sa; memset(&sa, 0, sizeof sa);
    {
        FILE *m = fopen("/proc/self/maps", "r"); char line[400];
        while (m && fgets(line, sizeof line, m)) {
            unsigned long lo, hi, off; char perms[8], path[300] = "";
            if (sscanf(line, "%lx-%lx %7s %lx %*s %*s %299s", &lo, &hi, perms, &off, path) >= 4 && perms[2] == 'x' && strstr(path, "fs2_open")) {
                fso_lo = lo - off; if (!fso_hi || hi > fso_hi) fso_hi = hi; /* file offset 0 == load base for the first segment */
            }
        }
        if (m) fclose(m);
    }
    sa.sa_sigaction = on_prof; sa.sa_flags = SA_RESTART | SA_SIGINFO; sigaction(SIGPROF, &sa, NULL);
    sa.sa_flags = SA_RESTART; sa.sa_handler = on_reset; sigaction(SIGUSR1, &sa, NULL);
    pthread_t t; pthread_create(&t, NULL, sampler, NULL);
}
