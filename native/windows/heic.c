// Decodes HEIC photos with the codec that Windows takes from its store.
#include <stddef.h>
#include <stdint.h>

#ifdef _WIN32
#define COBJMACROS
#include <windows.h>
#include <initguid.h>
#include <stdlib.h>
#include <string.h>
#include <wincodec.h>

// The pixels between the two calls below, which one thread makes in a row.
static _Thread_local uint8_t *held;
static _Thread_local size_t held_size;

static HRESULT decode(IWICImagingFactory *factory, const uint8_t *data, DWORD len, uint32_t *w, uint32_t *h) {
    IWICStream *stream = NULL;
    IWICBitmapDecoder *decoder = NULL;
    IWICBitmapFrameDecode *frame = NULL;
    IWICBitmapSource *rgba = NULL;
    HRESULT r = IWICImagingFactory_CreateStream(factory, &stream);
    if (SUCCEEDED(r)) r = IWICStream_InitializeFromMemory(stream, (BYTE *)data, len);
    if (SUCCEEDED(r)) r = IWICImagingFactory_CreateDecoderFromStream(factory, (IStream *)stream, NULL, WICDecodeMetadataCacheOnDemand, &decoder);
    if (SUCCEEDED(r)) r = IWICBitmapDecoder_GetFrame(decoder, 0, &frame);
    if (SUCCEEDED(r)) r = WICConvertBitmapSource(&GUID_WICPixelFormat32bppRGBA, (IWICBitmapSource *)frame, &rgba);
    if (SUCCEEDED(r)) r = IWICBitmapSource_GetSize(rgba, w, h);
    if (SUCCEEDED(r) && (*w == 0 || *h == 0 || (uint64_t)*w * *h > UINT32_MAX / 4)) r = E_FAIL;
    if (SUCCEEDED(r)) {
        held_size = (size_t)*w * *h * 4;
        held = malloc(held_size);
        r = held ? IWICBitmapSource_CopyPixels(rgba, NULL, *w * 4, (UINT)held_size, held) : E_OUTOFMEMORY;
    }
    if (rgba) IWICBitmapSource_Release(rgba);
    if (frame) IWICBitmapFrameDecode_Release(frame);
    if (decoder) IWICBitmapDecoder_Release(decoder);
    if (stream) IWICStream_Release(stream);
    return r;
}

// Decodes a photo and writes its width and height, of 4 bytes each. 1 when it is ready for
// `apheresis_heic_take`, -1 without a codec, 0 when the photo cannot be read.
int32_t apheresis_heic_open(const uint8_t *data, uint64_t len, uint8_t *size, uint64_t cap) {
    uint32_t dims[2] = {0, 0};
    IWICImagingFactory *factory = NULL;
    free(held);
    held = NULL;
    if (cap < sizeof(dims) || len > UINT32_MAX) return 0;
    HRESULT com = CoInitializeEx(NULL, COINIT_MULTITHREADED);
    HRESULT r = CoCreateInstance(&CLSID_WICImagingFactory, NULL, CLSCTX_INPROC_SERVER, &IID_IWICImagingFactory, (void **)&factory);
    if (SUCCEEDED(r)) r = decode(factory, data, (DWORD)len, &dims[0], &dims[1]);
    if (factory) IWICImagingFactory_Release(factory);
    if (SUCCEEDED(com)) CoUninitialize();
    if (SUCCEEDED(r)) {
        memcpy(size, dims, sizeof(dims));
        return 1;
    }
    free(held);
    held = NULL;
    // The second and third answers come when there is the extension of HEIF but not the one of HEVC.
    return r == WINCODEC_ERR_COMPONENTNOTFOUND || r == WINCODEC_ERR_COMPONENTINITIALIZEFAILURE
        || r == (HRESULT)0xC00D5212 /* MF_E_TOPO_CODEC_NOT_FOUND */ ? -1 : 0;
}

// Hands over the pixels: red, green, blue and alpha.
int32_t apheresis_heic_take(uint8_t *out, uint64_t cap) {
    int32_t fits = held && cap == held_size;
    if (fits) memcpy(out, held, held_size);
    free(held);
    held = NULL;
    return fits;
}
#endif
