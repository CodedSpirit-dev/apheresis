// Decodes HEIC photos with libheif, which most desktops have. The program looks for libheif at the first HEIC photo.
// Thus Apheresis also operates without it.
#include <stddef.h>
#include <stdint.h>

#ifdef __linux__
#include <dlfcn.h>
#include <pthread.h>
#include <stdlib.h>
#include <string.h>

// The declarations of `heif.h` for the few functions that this file uses.
typedef struct { int code, subcode; const char *message; } Answer;
enum { OK = 0, HEVC = 1, COLORSPACE_RGB = 1, CHROMA_RGBA = 11, CHANNEL_INTERLEAVED = 10 };

static struct {
    void *(*context_alloc)(void);
    void (*context_free)(void *);
    Answer (*read)(void *, const void *, size_t, const void *);
    Answer (*primary)(void *, void **);
    void (*handle_release)(const void *);
    Answer (*decode)(const void *, void **, int, int, const void *);
    int (*width)(const void *, int);
    int (*height)(const void *, int);
    const uint8_t *(*plane)(const void *, int, int *);
    void (*image_release)(const void *);
    int (*can_decode)(int);
} heif;
static int ready;
static pthread_once_t once = PTHREAD_ONCE_INIT;

static void load(void) {
    const char *names[] = {
        "heif_context_alloc", "heif_context_free", "heif_context_read_from_memory_without_copy",
        "heif_context_get_primary_image_handle", "heif_image_handle_release", "heif_decode_image",
        "heif_image_get_width", "heif_image_get_height", "heif_image_get_plane_readonly", "heif_image_release",
        "heif_have_decoder_for_format",
    };
    void *library = dlopen("libheif.so.1", RTLD_NOW | RTLD_LOCAL);
    if (!library) return;
    for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
        void *found = dlsym(library, names[i]);
        if (!found) return;
        memcpy((char *)&heif + i * sizeof(void *), &found, sizeof(found));
    }
    ready = 1;
}

// The pixels between the two calls below. One thread does the two calls in sequence.
static _Thread_local uint8_t *held;
static _Thread_local size_t held_size;

static int copy_rows(const void *image, uint32_t dims[2]) {
    int w = heif.width(image, CHANNEL_INTERLEAVED), h = heif.height(image, CHANNEL_INTERLEAVED), stride = 0;
    const uint8_t *rows = heif.plane(image, CHANNEL_INTERLEAVED, &stride);
    if (!rows || w <= 0 || h <= 0) return 0;
    held_size = (size_t)w * (size_t)h * 4;
    held = malloc(held_size);
    if (!held) return 0;
    for (size_t y = 0; y < (size_t)h; y++) memcpy(held + y * (size_t)w * 4, rows + y * (size_t)stride, (size_t)w * 4);
    dims[0] = (uint32_t)w;
    dims[1] = (uint32_t)h;
    return 1;
}

// Decodes a photo and writes its width and its height, of 4 bytes each. Returns 1 when the photo is ready for
// `apheresis_heic_take`, -1 if there is no decoder, and 0 if it cannot read the photo.
int32_t apheresis_heic_open(const uint8_t *data, uint64_t len, uint8_t *size, uint64_t cap) {
    uint32_t dims[2] = {0, 0};
    void *handle = NULL, *image = NULL;
    int done = 0;
    free(held);
    held = NULL;
    pthread_once(&once, load);
    if (!ready) return -1;
    void *context = heif.context_alloc();
    if (!context || cap < sizeof(dims)) return 0;
    Answer a = heif.read(context, data, len, NULL);
    if (a.code == OK) a = heif.primary(context, &handle);
    if (a.code == OK) a = heif.decode(handle, &image, COLORSPACE_RGB, CHROMA_RGBA, NULL);
    if (a.code == OK) done = copy_rows(image, dims);
    if (image) heif.image_release(image);
    if (handle) heif.handle_release(handle);
    heif.context_free(context);
    if (done) memcpy(size, dims, sizeof(dims));
    // If its plugin is missing, the error is the same as the error of a damaged photo.
    return done ? 1 : heif.can_decode(HEVC) ? 0 : -1;
}

// Delivers the pixels: red, green, blue and alpha.
int32_t apheresis_heic_take(uint8_t *out, uint64_t cap) {
    int32_t fits = held && cap == held_size;
    if (fits) memcpy(out, held, held_size);
    free(held);
    held = NULL;
    return fits;
}
#endif
