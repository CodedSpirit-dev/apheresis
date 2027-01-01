// Decodes HEIC photos with the decoder of macOS.
#import "apheresis_mac.h"
#import <ImageIO/ImageIO.h>

// The pixels between the two calls below. One thread does the two calls in sequence.
static _Thread_local uint8_t *held;
static _Thread_local size_t held_size;

// Draws the photo upright, in sRGB.
static bool draw(CGImageRef image, uint32_t dims[2]) {
    size_t w = CGImageGetWidth(image), h = CGImageGetHeight(image);
    held_size = w * h * 4;
    held = calloc(held_size, 1);
    if (!held) return false;
    CGColorSpaceRef srgb = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef canvas = CGBitmapContextCreate(held, w, h, 8, w * 4, srgb, (CGBitmapInfo)kCGImageAlphaNoneSkipLast);
    CGColorSpaceRelease(srgb);
    if (!canvas) return false;
    CGContextDrawImage(canvas, CGRectMake(0, 0, w, h), image);
    CGContextRelease(canvas);
    for (size_t i = 3; i < held_size; i += 4) held[i] = 255;
    dims[0] = (uint32_t)w;
    dims[1] = (uint32_t)h;
    return true;
}

// Decodes a photo and writes its width and its height, of 4 bytes each. Returns 1 when the photo is ready for
// `apheresis_heic_take`, and 0 if it cannot read the photo.
int32_t apheresis_heic_open(const uint8_t *data, uint64_t len, uint8_t *size, uint64_t cap) {
    uint32_t dims[2] = {0, 0};
    bool done = false;
    free(held);
    held = NULL;
    if (cap < sizeof(dims)) return 0;
    @autoreleasepool {
        NSData *bytes = [NSData dataWithBytesNoCopy:(void *)data length:len freeWhenDone:NO];
        CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef)bytes, NULL);
        NSDictionary *upright = @{
            (id)kCGImageSourceCreateThumbnailFromImageAlways: @YES,
            (id)kCGImageSourceCreateThumbnailWithTransform: @YES,
        };
        size_t main = source ? CGImageSourceGetPrimaryImageIndex(source) : 0;
        CGImageRef image = source ? CGImageSourceCreateThumbnailAtIndex(source, main, (__bridge CFDictionaryRef)upright) : NULL;
        if (image) done = draw(image, dims);
        if (image) CGImageRelease(image);
        if (source) CFRelease(source);
    }
    if (done) memcpy(size, dims, sizeof(dims));
    return done;
}

// Delivers the pixels: red, green, blue and alpha.
int32_t apheresis_heic_take(uint8_t *out, uint64_t cap) {
    int32_t fits = held && cap == held_size;
    if (fits) memcpy(out, held, held_size);
    free(held);
    held = NULL;
    return fits;
}
