// Minimal but correct JPEG EXIF parser for the re-implemented libqpicjni156.so.
// Parses the APP1 EXIF sub-structure (IFD0, ExifTag, GPS, Thub) and stores each
// tag with its TIFF data type and packed value bytes so the JNI layer can
// present Integer / Double / String / byte[] exactly as the app expects.
#include "qpic_internal.h"

#include <string.h>
#include <stdint.h>

namespace {

struct Tiff {
    const unsigned char *p;
    size_t len;
    bool le;

    uint16_t u16(size_t o) const {
        return le ? (uint16_t)(p[o] | (p[o + 1] << 8))
                  : (uint16_t)((p[o] << 8) | p[o + 1]);
    }
    uint32_t u32(size_t o) const {
        return le ? (uint32_t)p[o] | (uint32_t)p[o + 1] << 8 | (uint32_t)p[o + 2] << 16 | (uint32_t)p[o + 3] << 24
                  : (uint32_t)p[o] << 24 | (uint32_t)p[o + 1] << 16 | (uint32_t)p[o + 2] << 8 | p[o + 3];
    }
};

static int typeSizeOf(int type) {
    switch (type) {
        case ET_BYTE: case ET_ASCII: return 1;
        case ET_SHORT: case ET_WORD: return 2;
        case ET_LONG: case ET_SLONG: case ET_DWORD: return 4;
        case ET_RATIONAL: case ET_SRATIONAL: return 8;
        default: return 1;
    }
}

// Parse one IFD and register its entries into `exif`. `depth` bounds the
// recursion so malformed EXIF with cyclic IFD pointers cannot loop/overflow.
static void parseIfd(ExifData *exif, const Tiff &t, size_t ifdOffset, int depth,
                     bool overrideExisting) {
    if (depth > 8 || ifdOffset + 6 > t.len) return;
    uint16_t count = t.u16(ifdOffset);
    for (int i = 0; i < count; ++i) {
        size_t e = ifdOffset + 2 + (size_t)i * 12;
        if (e + 12 > t.len) break;
        unsigned short id = t.u16(e);
        unsigned short type = t.u16(e + 2);
        uint32_t countV = t.u32(e + 4);
        uint32_t valueOrOffset = t.u32(e + 8);

        ExifEntry ent;
        ent.id = id;
        ent.type = type;
        ent.le = t.le;
        ent.count = countV;

        int ts = typeSizeOf(type);
        size_t total = (size_t)ts * countV;
        if (total <= 4) {
            ent.raw.resize(4, 0);
            memcpy(ent.raw.data(), t.p + e + 8, total);
        } else if ((size_t)valueOrOffset + total <= t.len) {
            ent.raw.assign(t.p + valueOrOffset, t.p + valueOrOffset + total);
        }
        // First-wins by default (IFD0 beats IFD1's duplicated tags), but the
        // GPS IFD overrides colliding low tag ids: some cameras (e.g. OnePlus)
        // carry Interop-like 0x0001/0x0002 tags inside the Exif IFD, which
        // would otherwise shadow GPSLatitudeRef / GPSLatitude.
        if (overrideExisting || exif->entries.find(id) == exif->entries.end())
            exif->entries[id] = ent;

        // Follow referenced sub-IFDs: ExifTag 0x8769 and GPS Info 0x8825.
        // (Interoperability IFD is intentionally not followed: its tags
        // 0x0001/0x0002 collide with GPSLatitudeRef/GPSLatitude.)
        if (id == 0x8825 || id == 0x8769) {
            size_t sub = (size_t)valueOrOffset;
            if (sub + 6 <= t.len)
                parseIfd(exif, t, sub, depth + 1, id == 0x8825);
        }
    }
    // Next IFD offset (bounds-checked before reading).
    size_t nextPtr = ifdOffset + 2 + (size_t)count * 12;
    if (nextPtr + 4 <= t.len) {
        size_t nextIfd = (size_t)t.u32(nextPtr);
        if (nextIfd != 0 && nextIfd != ifdOffset && nextIfd + 6 <= t.len) {
            parseIfd(exif, t, nextIfd, depth + 1, false);
        }
    }
}

// Read an unsigned 16-bit value from raw bytes using the entry's byte order.
static uint16_t rawU16(const ExifEntry &e, size_t off) {
    return e.le ? (uint16_t)(e.raw[off] | (e.raw[off + 1] << 8))
                : (uint16_t)((e.raw[off] << 8) | e.raw[off + 1]);
}
// Read an unsigned 32-bit value from raw bytes using the entry's byte order.
static uint32_t rawU32(const ExifEntry &e, size_t off) {
    return e.le ? (uint32_t)e.raw[off] | ((uint32_t)e.raw[off + 1] << 8) |
                  ((uint32_t)e.raw[off + 2] << 16) | ((uint32_t)e.raw[off + 3] << 24)
                : ((uint32_t)e.raw[off] << 24) | ((uint32_t)e.raw[off + 1] << 16) |
                  ((uint32_t)e.raw[off + 2] << 8) | (uint32_t)e.raw[off + 3];
}

// Read a rational value (num/den) as double.
static double readRational(const ExifEntry &e, int idx) {
    if (e.type == ET_RATIONAL || e.type == ET_SRATIONAL) {
        if ((size_t)(idx * 8 + 8) <= e.raw.size()) {
            uint32_t num = rawU32(e, (size_t)idx * 8);
            uint32_t den = rawU32(e, (size_t)idx * 8 + 4);
            if (den == 0) den = 1;
            return (double)num / (double)den;
        }
    }
    return 0.0;
}

// Read an integer value based on the entry's type.
static long readInteger(const ExifEntry &e, int idx) {
    switch (e.type) {
        case ET_BYTE:
            return idx < (int)e.raw.size() ? e.raw[idx] : 0;
        case ET_SHORT: case ET_WORD:
            return (size_t)(idx * 2 + 2) <= e.raw.size()
                   ? (long)rawU16(e, (size_t)idx * 2) : 0;
        case ET_LONG: case ET_SLONG: case ET_DWORD:
            return (size_t)(idx * 4 + 4) <= e.raw.size()
                   ? (long)rawU32(e, (size_t)idx * 4) : 0;
        case ET_RATIONAL: case ET_SRATIONAL:
            return (long)readRational(e, idx);
        default:
            return 0;
    }
}

}  // namespace

bool exifParse(const unsigned char *data, size_t len, ExifData *exif) {
    if (data == nullptr || len < 2 || data[0] != 0xFF || data[1] != 0xD8) return false;  // no SOI

    Tiff t{};
    bool haveTiff = false;

    size_t i = 2;
    while (i + 4 <= len) {
        if (data[i] != 0xFF) { i++; continue; }
        unsigned char marker = data[i + 1];
        if (marker == 0xD8) { i += 2; continue; }   // SOI
        if (marker == 0xD9) break;                  // EOI
        if (marker == 0x01) { i += 2; continue; }   // padding byte
        if (i + 4 > len) break;
        uint16_t segLen = (data[i + 2] << 8) | data[i + 3];
        if (segLen < 2 || (size_t)i + 2 + segLen > len) break;
        size_t segEnd = (size_t)i + 2 + segLen;
        size_t body = i + 4;

        if (marker == 0xE1) {  // APP1
            size_t hp = body;
            if (hp + 14 <= segEnd &&
                (data[hp] == 'E' || data[hp] == 'e') &&
                (data[hp + 1] == 'x' || data[hp + 1] == 'X') &&
                (data[hp + 2] == 'i' || data[hp + 2] == 'I') &&
                (data[hp + 3] == 'f' || data[hp + 3] == 'F') &&
                data[hp + 4] == 0 && data[hp + 5] == 0) {
                // TIFF header starts after the 6-byte "Exif\0\0" signature;
                // all IFD/value offsets are relative to it (not to file start).
                size_t tiffBase = hp + 6;
                Tiff tc{};
                tc.p = data + tiffBase;
                tc.len = segEnd - tiffBase;
                bool ii = (data[tiffBase] == 'I' && data[tiffBase + 1] == 'I');
                bool mm = (data[tiffBase] == 'M' && data[tiffBase + 1] == 'M');
                if ((ii || mm) && tc.len >= 8) {
                    tc.le = ii;
                    if (tc.u16(2) == 42) {
                        uint32_t ifd0 = tc.u32(4);
                        if ((size_t)ifd0 + 6 <= tc.len) {
                            parseIfd(exif, tc, ifd0, 0, false);
                            t = tc;
                            haveTiff = true;
                        }
                    }
                }
            } else if (hp + 29 <= segEnd &&
                       memcmp(data + hp, "http://ns.adobe.com/xap/1.0/", 28) == 0 &&
                       data[hp + 28] == 0) {
                // XMP packet: the original library flags Google Photo Sphere
                // panoramas by the presence of this namespace in the XMP.
                const char *q = (const char *)data + hp + 29;
                const char *endp = (const char *)data + segEnd;
                static const char kPanoNs[] = "http://ns.google.com/photos/1.0/panorama/";
                const size_t plen = sizeof(kPanoNs) - 1;
                for (; q + plen <= endp; ++q) {
                    if (memcmp(q, kPanoNs, plen) == 0) {
                        exif->isPanorama = true;
                        break;
                    }
                }
            }
        }
        i = segEnd;
    }

    // Cache image dimensions: prefer IFD0 (0x0100/0x0101), fall back to the
    // Exif IFD pixel dimensions (0xA002/0xA003).
    auto w = exif->entries.find(0x0100);
    if (w == exif->entries.end()) w = exif->entries.find(0xA002);
    auto h = exif->entries.find(0x0101);
    if (h == exif->entries.end()) h = exif->entries.find(0xA003);
    if (w != exif->entries.end()) exif->imageWidth = (int)readInteger(w->second, 0);
    if (h != exif->entries.end()) exif->imageHeight = (int)readInteger(h->second, 0);
    auto ord = exif->entries.find(0x0112);
    if (ord != exif->entries.end()) exif->orientation = (int)readInteger(ord->second, 0);

    // Embedded JPEG thumbnail from IFD1 (JPEGInterchangeFormat 0x0201 / 0x0202).
    if (haveTiff) {
        auto to = exif->entries.find(0x0201);
        auto tl = exif->entries.find(0x0202);
        if (to != exif->entries.end() && tl != exif->entries.end()) {
            long off = readInteger(to->second, 0);
            long sz = readInteger(tl->second, 0);
            if (off > 0 && sz > 0 && (size_t)off + (size_t)sz <= t.len)
                exif->thumbData.assign(t.p + off, t.p + off + sz);
        }
    }

    return true;
}

double exifGetRational(const ExifData *exif, unsigned short id, int idx) {
    auto it = exif->entries.find(id);
    if (it == exif->entries.end()) return 0.0;
    return readRational(it->second, idx);
}

long exifGetInteger(const ExifData *exif, unsigned short id, int idx) {
    auto it = exif->entries.find(id);
    if (it == exif->entries.end()) return 0;
    return readInteger(it->second, idx);
}

const ExifEntry *exifFind(const ExifData *exif, unsigned short id) {
    auto it = exif->entries.find(id);
    return it == exif->entries.end() ? nullptr : &it->second;
}

const char *exifGetAscii(const ExifData *exif, unsigned short id, size_t &outLen) {
    auto it = exif->entries.find(id);
    if (it == exif->entries.end()) return nullptr;
    const ExifEntry &e = it->second;
    if (e.type != ET_ASCII) return nullptr;
    outLen = e.raw.size();
    return (const char *)e.raw.data();
}
