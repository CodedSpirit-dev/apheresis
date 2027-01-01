// Saves the keys of the AI services in the keyring of the desktop, GNOME Keyring or KWallet, through libsecret. The
// program looks for libsecret when it is necessary. Thus Apheresis also operates without it.
#include <stddef.h>
#include <stdint.h>

#ifdef __linux__
#include <dlfcn.h>
#include <pthread.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

// The keyring can ask the user for its password. Thus the time limit is long. Some desktops lose that question.
enum { NAME_ROOM = 64, KEY_ROOM = 4096, WAIT_SECONDS = 60 };

// The declarations of `secret-schema.h`.
typedef struct {
    const char *name;
    int flags;
    struct { const char *name; int type; } attributes[32];
    int reserved;
    void *more[7];
} Schema;
static const Schema schema = { "com.codedspirit.apheresis", 0, { { "service", 0 } }, 0, { 0 } };

static int (*store)(const Schema *, const char *, const char *, const char *, void *, void **, ...);
static char *(*lookup)(const Schema *, void *, void **, ...);
static int (*clear)(const Schema *, void *, void **, ...);
static void (*release)(char *);
static void (*disconnect)(void);
static void *(*new_stop)(void);
static void (*pull_stop)(void *);
static void (*free_object)(void *);
static pthread_once_t once = PTHREAD_ONCE_INIT;

static void *find(void *library, const char *name) { return library ? dlsym(library, name) : NULL; }

static void load(void) {
    void *library = dlopen("libsecret-1.so.0", RTLD_NOW | RTLD_LOCAL);
    *(void **)&store = find(library, "secret_password_store_sync");
    *(void **)&lookup = find(library, "secret_password_lookup_sync");
    *(void **)&clear = find(library, "secret_password_clear_sync");
    *(void **)&release = find(library, "secret_password_free");
    *(void **)&disconnect = find(library, "secret_service_disconnect");
    // GLib comes with libsecret.
    *(void **)&new_stop = find(library, "g_cancellable_new");
    *(void **)&pull_stop = find(library, "g_cancellable_cancel");
    *(void **)&free_object = find(library, "g_object_unref");
    if (!disconnect || !new_stop || !pull_stop || !free_object) store = NULL, lookup = NULL, clear = NULL;
}

// Stops a call to the keyring that takes too much time.
typedef struct { void *stop; int over; pthread_t thread; pthread_mutex_t lock; pthread_cond_t changed; } Limit;

static void *watch(void *given) {
    Limit *l = given;
    struct timespec end;
    clock_gettime(CLOCK_REALTIME, &end);
    end.tv_sec += WAIT_SECONDS;
    pthread_mutex_lock(&l->lock);
    while (!l->over && pthread_cond_timedwait(&l->changed, &l->lock, &end) == 0) {}
    int late = !l->over;
    pthread_mutex_unlock(&l->lock);
    if (late) pull_stop(l->stop);
    return NULL;
}

// Returns 0 if the system cannot start a thread.
static int start(Limit *l) {
    *l = (Limit){ .stop = new_stop(), .lock = PTHREAD_MUTEX_INITIALIZER, .changed = PTHREAD_COND_INITIALIZER };
    if (pthread_create(&l->thread, NULL, watch, l) == 0) return 1;
    free_object(l->stop);
    return 0;
}

// If the keyring failed, it is possible that it started again. Thus the next call looks for it.
static void finish(Limit *l, int failed) {
    pthread_mutex_lock(&l->lock);
    l->over = 1;
    pthread_cond_signal(&l->changed);
    pthread_mutex_unlock(&l->lock);
    pthread_join(l->thread, NULL);
    if (failed) disconnect();
    free_object(l->stop);
}

// A string of C. Returns 0 if the text does not fit.
static int text_of(const uint8_t *from, uint64_t len, char *out, size_t room) {
    if (len >= room) return 0;
    memcpy(out, from, len);
    out[len] = 0;
    return 1;
}

// Saves a key, or deletes it if the new key is empty. Returns 1 when it is complete.
int32_t apheresis_key_save(const uint8_t *name, uint64_t name_len, const uint8_t *key, uint64_t len) {
    char service[NAME_ROOM], text[KEY_ROOM];
    pthread_once(&once, load);
    if (!store || !clear || !text_of(name, name_len, service, sizeof(service)) || !text_of(key, len, text, sizeof(text))) return 0;
    Limit limit;
    if (!start(&limit)) return 0;
    void *problem = NULL;
    if (len == 0) clear(&schema, limit.stop, &problem, "service", service, NULL);
    else store(&schema, "default", "Apheresis", text, limit.stop, &problem, "service", service, NULL);
    finish(&limit, problem != NULL);
    explicit_bzero(text, sizeof(text));
    return !problem;
}

// Writes a saved key to `out` and returns its length. Returns 0 if there is no key.
int32_t apheresis_key_read(const uint8_t *name, uint64_t name_len, uint8_t *out, uint64_t cap) {
    char service[NAME_ROOM];
    pthread_once(&once, load);
    if (!lookup || !release || !text_of(name, name_len, service, sizeof(service))) return 0;
    Limit limit;
    if (!start(&limit)) return 0;
    void *problem = NULL;
    char *key = lookup(&schema, limit.stop, &problem, "service", service, NULL);
    finish(&limit, problem != NULL);
    if (!key) return 0;
    size_t n = strlen(key);
    if (n > cap) n = 0;
    memcpy(out, key, n);
    release(key);
    return (int32_t)n;
}
#endif
