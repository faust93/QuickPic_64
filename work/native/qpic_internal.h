// Internal shared definitions for the re-implemented libqpicjni156.so.
// Provides 64-bit-compatible replacements for the 32-bit ARM library that
// backed com.alensw.jni.JniUtils (EXIF parsing, GIF decoding and file
// utilities). The JNI layer exposes the exact same exported symbols so the
// app's smali needs no changes.
#ifndef QPIC_INTERNAL_H
#define QPIC_INTERNAL_H

#include <map>
#include <string>
#include <vector>
#include <cstdint>

// ---------------------------------------------------------------------------
// GIF
// ---------------------------------------------------------------------------
struct GifFrame {
    int width = 0;
    int height = 0;
    int delayCs = 0;          // frame delay in centiseconds
    int disposal = 0;         // 0=none 1=none(bg restored) 2=prev restored 3=bg
    int transparent = -1;     // transparent color index (-1 = none, -2 = any)
    std::vector<unsigned char> rgba;  // composited frame, width*height*4 bytes
};

struct GifMovie {
    int width = 0;
    int height = 0;
    int frameCount = 0;
    int duration = 0;         // single frame delay used by gifGetDuration
    int bgR = 0, bgG = 0, bgB = 0, bgA = 0;
    std::vector<GifFrame> frames;
    std::vector<unsigned char> data;  // whole GIF file bytes
};

// ---------------------------------------------------------------------------
// EXIF
// ---------------------------------------------------------------------------
// EXIF data types (matches ExifByteType used by the original library).
enum ExifType {
    ET_BYTE = 1,
    ET_ASCII = 2,
    ET_SHORT = 3,
    ET_LONG = 4,
    ET_RATIONAL = 5,
    ET_SLONG = 6,
    ET_SRATIONAL = 7,
    ET_WORD = 8,
    ET_DWORD = 9
};

struct ExifEntry {
    unsigned short id = 0;
    int type = 0;               // ExifType
    bool le = true;             // byte order of the source TIFF ("II" = little)
    unsigned long count = 0;
    std::vector<unsigned char> raw;  // value bytes, type-packed
};

struct ExifData {
    std::map<unsigned short, ExifEntry> entries;
    std::vector<unsigned char> thumbData;  // IFD1 thumbnail JPEG bytes
    std::vector<unsigned char> rawData;    // original JPEG bytes (for save)
    int imageWidth = 0;
    int imageHeight = 0;
    int orientation = 1;
    int rotationDeg = 0;
    bool isPanorama = false;  // XMP declares the Google Photo Sphere panorama namespace
};

// ---------------------------------------------------------------------------
// File-system scanner handle (used by the transfer / cloud scan routines).
// ---------------------------------------------------------------------------
struct FsScanner {
    int cancelled = 0;
    std::string extensions;     // raw extension string passed to fsInitExtensions
    uint32_t typeMask = 0;      // derived file-type bitmask
    void *method = nullptr;     // jobject (global), reflective callback
    void *invokeId = nullptr;    // jmethodid of Method.invoke
};

// ---------------------------------------------------------------------------
// Global handle tables (int handle -> object). Handles are small positive
// indices so they fit in a 32-bit int on any ABI.
// ---------------------------------------------------------------------------
std::map<int, ExifData *> &exifHandles();
std::map<int, GifMovie *> &gifHandles();
std::map<int, unsigned char *> &gifBufferHandles();
std::map<int, FsScanner *> &scannerHandles();

// Allocate a fresh handle index. Handle 0 is the app's null sentinel (it
// checks `if-eqz handle`), so allocation starts at 1.
template <typename T>
int allocHandle(std::map<int, T> &table) {
    int h = 1;
    while (table.count(h)) h++;
    return h;
}

// Base directory used by the scanners (set by init).
const std::string &scanBasePath();
void setScanBasePath(const std::string &path);

// ---------------------------------------------------------------------------
// EXIF parser helpers (exif_parser.cpp)
// ---------------------------------------------------------------------------
bool exifParse(const unsigned char *data, size_t len, ExifData *exif);
double exifGetRational(const ExifData *exif, unsigned short id, int idx);
long exifGetInteger(const ExifData *exif, unsigned short id, int idx);
const ExifEntry *exifFind(const ExifData *exif, unsigned short id);
const char *exifGetAscii(const ExifData *exif, unsigned short id, size_t &outLen);

// ---------------------------------------------------------------------------
// GIF decoder helpers (gif_decoder.cpp)
// ---------------------------------------------------------------------------
bool gifParse(const unsigned char *data, size_t len, GifMovie *movie);
bool gifDecodeFrameBytes(const GifMovie *movie, int index,
                         std::vector<unsigned char> &out);

#endif // QPIC_INTERNAL_H
