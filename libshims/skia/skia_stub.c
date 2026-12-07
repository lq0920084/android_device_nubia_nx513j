/*
 * Minimal stand-in for the libskia.so that the stock (Android 5.1) camera
 * HAL links against. Android 9 no longer ships libskia.so; the HAL only
 * uses SkBitmap construction/destruction and SkImageDecoder::DecodeFile,
 * so provide no-op versions and report decode failure.
 */
#include <stdbool.h>

/* SkBitmap::SkBitmap() */
void _ZN8SkBitmapC1Ev(void *self) { (void)self; }
/* SkBitmap::~SkBitmap() */
void _ZN8SkBitmapD1Ev(void *self) { (void)self; }

/* SkImageDecoder::DecodeFile(const char*, SkBitmap*, SkColorType, Mode, Format*) */
bool _ZN14SkImageDecoder10DecodeFileEPKcP8SkBitmap11SkColorTypeNS_4ModeEPNS_6FormatE(
        const char *file, void *bitmap, int color_type, int mode, void *format) {
    (void)file; (void)bitmap; (void)color_type; (void)mode; (void)format;
    return false;
}
