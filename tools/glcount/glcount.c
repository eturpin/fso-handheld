/* GL call counter for aarch64: LD_PRELOAD=libglcount.so
 *
 * FreeSpace Open loads every GL function through SDL_GL_GetProcAddress(). This library interposes that function and hands
 * out a tiny counting trampoline per GL function (it bumps a counter and tail-jumps to the real function without touching
 * the argument registers), plus counts frames via SDL_GL_SwapWindow. Every 5 s it writes calls per frame for the busiest
 * functions to $GLCOUNT_OUT (default /tmp/glcount.txt). Measurement aid only. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

#define MAXF 1024
typedef struct { char name[64]; volatile uint64_t count; uint64_t last; void *stub; } Entry;
static Entry entries[MAXF];
static int nentries;
static volatile uint64_t frames, last_frames;
static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static uint8_t *stubmem; static size_t stubused;

static void *make_stub(volatile uint64_t *counter, void *target)
{
    if (!stubmem) {
        stubmem = mmap(NULL, 1 << 16, PROT_READ | PROT_WRITE | PROT_EXEC, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
        if (stubmem == MAP_FAILED) { stubmem = NULL; return NULL; }
    }
    if (stubused + 40 > (1 << 16)) return NULL;
    uint32_t *c = (uint32_t *)(stubmem + stubused);
    c[0] = 0x580000D0; /* ldr x16, [pc, #24]  -> counter address */
    c[1] = 0xF9400211; /* ldr x17, [x16] */
    c[2] = 0x91000631; /* add x17, x17, #1 */
    c[3] = 0xF9000211; /* str x17, [x16] */
    c[4] = 0x58000090; /* ldr x16, [pc, #16]  -> target */
    c[5] = 0xD61F0200; /* br x16 */
    *(uint64_t *)(c + 6) = (uint64_t)counter;
    *(uint64_t *)(c + 8) = (uint64_t)target;
    __builtin___clear_cache((char *)c, (char *)c + 40);
    void *r = c; stubused += 40; return r;
}

void *SDL_GL_GetProcAddress(const char *name)
{
    static void *(*real)(const char *);
    if (!real) real = dlsym(RTLD_NEXT, "SDL_GL_GetProcAddress");
    void *target = real(name);
    if (!target || strncmp(name, "gl", 2) != 0) return target;
    pthread_mutex_lock(&lock);
    for (int i = 0; i < nentries; i++)
        if (!strcmp(entries[i].name, name)) { void *s = entries[i].stub; pthread_mutex_unlock(&lock); return s ? s : target; }
    void *stub = NULL;
    if (nentries < MAXF) {
        Entry *e = &entries[nentries];
        strncpy(e->name, name, 63);
        stub = make_stub(&e->count, target);
        e->stub = stub;
        nentries++;
    }
    pthread_mutex_unlock(&lock);
    return stub ? stub : target;
}

int SDL_GL_SwapWindow(void *window)
{
    static int (*real)(void *);
    if (!real) real = dlsym(RTLD_NEXT, "SDL_GL_SwapWindow");
    frames++;
    return real(window);
}

static int cmp(const void *a, const void *b)
{
    const Entry *x = a, *y = b;
    uint64_t dx = x->count - x->last, dy = y->count - y->last;
    return (dx < dy) - (dx > dy);
}

static void *reporter(void *arg)
{
    (void)arg;
    for (;;) {
        sleep(5);
        const char *out = getenv("GLCOUNT_OUT");
        FILE *f = fopen(out ? out : "/tmp/glcount.txt", "w");
        if (!f) continue;
        static Entry snap[MAXF];
        pthread_mutex_lock(&lock);
        int n = nentries; memcpy(snap, entries, sizeof(Entry) * n);
        pthread_mutex_unlock(&lock);
        uint64_t fr = frames - last_frames;
        qsort(snap, n, sizeof(Entry), cmp);
        uint64_t total = 0;
        for (int i = 0; i < n; i++) total += snap[i].count - snap[i].last;
        fprintf(f, "frames=%llu total_calls=%llu calls/frame=%.1f\n", (unsigned long long)fr, (unsigned long long)total, fr ? (double)total / fr : 0.0);
        for (int i = 0; i < n && i < 40; i++) {
            uint64_t d = snap[i].count - snap[i].last;
            if (!d) break;
            fprintf(f, "%8.1f  %s\n", fr ? (double)d / fr : 0.0, snap[i].name);
        }
        fclose(f);
        pthread_mutex_lock(&lock);
        for (int i = 0; i < nentries; i++) entries[i].last = entries[i].count;
        pthread_mutex_unlock(&lock);
        last_frames = frames;
    }
    return NULL;
}

__attribute__((constructor)) static void init(void)
{
    pthread_t t;
    pthread_create(&t, NULL, reporter, NULL);
}
