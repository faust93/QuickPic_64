// GIF decoder for the re-implemented libqpicjni156.so.
// Parses GIF87a/GIF89a files, decompresses frames with LZW and composites
// them honouring GIF disposal methods. All helpers used by the JNI layer live
// here.
#include "qpic_internal.h"

#include <string.h>
#include <stdlib.h>
#include <stdint.h>
#include <vector>
#include <functional>

namespace {

// Canonical GIF LZW decoder. Emits decoded pixel indices (LSB-first per GIF).
// `stream` is the already-flattened run of sub-blocks; `minCodeSize` is the
// decoder code size; `ct` / `ctEntries` is the colour table used to seed the
// LZW dictionary.
bool gifLzwDecode(const unsigned char *p, size_t len, int minCodeSize,
                  const unsigned char *ct, int ctEntries,
                  std::vector<unsigned char> &out) {
    const int clearCode = 1 << minCodeSize;
    const int eofCode = clearCode + 1;
    const int maxCodes = 4096;

    // String table: each code expands to a byte string.
    // lastByte[c] = last byte of string(c); link[c] = prefix code (-1 = single).
    std::vector<uint8_t> lastByte(maxCodes, 0);
    std::vector<int> link(maxCodes, -1);

    size_t pos = 0;
    int bit = 0;
    auto readCode = [&]() -> int {
        int value = 0;
        for (int i = 0; i < minCodeSize + 1; i++) {
            if (bit == 8) {
                bit = 0;
                int b = p[pos++];
                if (b == 0) {  // sub-block terminator: skip next block header
                    if (pos < len) pos += p[pos];
                } else {
                    pos += b;
                }
            }
            value |= ((p[pos] >> bit) & 1) << i;
            bit++;
        }
        return value;
    };

    int avail = clearCode + 2;
    int oldCode = -1;

    std::function<void(int)> emit = [&](int c) {
        if (link[c] != -1) emit(link[c]);
        out.push_back(lastByte[c]);
    };

    std::vector<unsigned char> scratch;
    int code = readCode();
    while (code != eofCode) {
        if (code == clearCode) {
            avail = clearCode + 2;
            oldCode = -1;
            code = readCode();
            continue;
        }
        if (code >= avail) {
            if (oldCode == -1) break;
            emit(oldCode);
            emit(oldCode);  // magic: repeat previous string + its first byte
        } else {
            emit(code);
        }
        if (oldCode != -1 && avail < maxCodes) {
            int firstByte;
            if (code >= avail) {
                firstByte = lastByte[oldCode];
            } else {
                firstByte = ct[code];
            }
            lastByte[avail] = firstByte;
            link[avail] = oldCode;
            avail++;
        }
        oldCode = code;
        code = readCode();
    }
    out.swap(scratch);
    return true;
}

}  // namespace

// Parse a GIF from a byte buffer, decoding and compositing frames onto a
// running canvas. Returns false only on a hard parse failure. After this
// returns, movie->frames[i].rgba holds the *composited* canvas as of frame i.
bool gifParse(const unsigned char *data, size_t len, GifMovie *movie) {
    if (data == nullptr || len < 18) return false;
    if (memcmp(data, "GIF87a", 6) != 0 && memcmp(data, "GIF89a", 6) != 0) return false;

    movie->width = data[6] | (data[7] << 8);
    movie->height = data[8] | (data[9] << 8);
    int gctFlag = (data[10] & 0x80) >> 7;
    int gctSize = 1 << (data[10] & 0x07 + 1);
    size_t off = 18;

    unsigned char gct[256 * 3];
    memset(gct, 0, sizeof(gct));
    if (gctFlag && off + gctSize * 3 <= len) {
        memcpy(gct, data + off, gctSize * 3);
        off += gctSize * 3;
    }

    std::vector<unsigned char> canvas(movie->width * movie->height * 4, 0);
    int frameIndex = 0;

    while (off < len) {
        unsigned char mark = data[off++];
        if (mark == 0x21) {  // extension / comment
            if (off >= len) break;
            int blockSize = data[off++];
            int extType = data[off++];
            if (extType == 0xF9) {  // graphic control extension
                int disposal = (data[off] & 0x1C) >> 2;
                int transparency = data[off + 2] & 0x01;
                int delayLo = data[off + 1];
                int delayHi = data[off];
                // Metadata is stashed on the placeholder frame created at
                // image-separator time; if none exists yet (first frame) it is
                // simply ignored, matching GIF semantics.
                if (frameIndex > 0) {
                    movie->frames[frameIndex - 1].disposal = disposal;
                    movie->frames[frameIndex - 1].delayCs = delayHi * 256 + delayLo;
                    movie->frames[frameIndex - 1].transparent = transparency ? -2 : -1;
                }
            }
            while (blockSize != 0 && off < len) {
                blockSize = data[off++];
                off += blockSize;
            }
        } else if (mark == 0x3B) {  // trailer
            break;
        } else if (mark == 0x2C) {  // image separator
            if (off + 9 > len) break;
            int ix = data[off] | (data[off + 1] << 8);
            int iy = data[off + 2] | (data[off + 3] << 8);
            int iw = data[off + 4] | (data[off + 5] << 8);
            int ih = data[off + 6] | (data[off + 7] << 8);
            int lctFlag = (data[off + 8] & 0x80) >> 7;
            int lctSize = 1 << (data[off + 8] & 0x07 + 1);
            size_t dataStart = off + 9;

            unsigned char lct[256 * 3];
            memset(lct, 0, sizeof(lct));
            if (lctFlag && dataStart + lctSize * 3 <= len) {
                memcpy(lct, data + dataStart, lctSize * 3);
                dataStart += lctSize * 3;
            }
            if (dataStart >= len) break;
            int minCodeSize = data[dataStart++];

            std::vector<unsigned char> stream;
            int bl = 0;
            size_t ds = dataStart;
            while (bl != 0) {
                if (ds >= len) break;
                bl = data[ds++];
                if (ds + bl > len) break;
                stream.insert(stream.end(), data + ds, data + ds + bl);
                ds += bl;
            }

            std::vector<unsigned char> pixels;
            gifLzwDecode(stream.data(), stream.size(), minCodeSize,
                         lctFlag ? lct : (gctFlag ? gct : nullptr),
                         lctFlag ? (1 << lctSize) : (gctFlag ? gctSize : 0),
                         pixels);

            GifFrame frame;
            frame.width = iw;
            frame.height = ih;
            frame.disposal = frameIndex == 0 ? 0 : movie->frames[frameIndex - 1].disposal;
            frame.delayCs = frameIndex == 0 ? 0 : movie->frames[frameIndex - 1].delayCs;
            frame.transparent = frameIndex == 0 ? -1 : movie->frames[frameIndex - 1].transparent;

            // Composite this frame onto the running canvas.
            const unsigned char *pal = lctFlag ? lct : (gctFlag ? gct : nullptr);
            for (size_t y = 0; y < (size_t)ih; ++y) {
                for (size_t x = 0; x < (size_t)iw; ++x) {
                    size_t pi = y * iw + x;
                    if (pi >= pixels.size()) break;
                    unsigned char px = pixels[pi];
                    int r, g, b, a = 255;
                    if (pal) {
                        unsigned int idx = px;
                        r = pal[idx * 3 + 0];
                        g = pal[idx * 3 + 1];
                        b = pal[idx * 3 + 2];
                    } else {
                        r = g = b = px;
                    }
                    if ((int)px == frame.transparent) a = 0;
                    int dx = ix + (int)x, dy = iy + (int)y;
                    if (dx < 0 || dy < 0 || dx >= movie->width || dy >= movie->height) continue;
                    int dst = ((dy * movie->width + dx) * 4);
                    canvas[dst + 0] = (unsigned char)r;
                    canvas[dst + 1] = (unsigned char)g;
                    canvas[dst + 2] = (unsigned char)b;
                    canvas[dst + 3] = (unsigned char)a;
                }
            }

            // Capture the composited canvas as this frame's rendered image.
            frame.rgba = canvas;
            movie->frames.push_back(frame);
            frameIndex++;
        } else {
            size_t s = off;
            while (s < len && data[s] != 0x2C && data[s] != 0x3B) s++;
            off = s;
        }
    }

    movie->frameCount = frameIndex;
    movie->duration = frameIndex ? movie->frames[0].delayCs : 0;
    return frameIndex > 0;
}

// Composite frame `index` onto a fresh canvas and copy the result into `out`
// (RGBA, width*height*4). Returns false if the index is out of range.
bool gifDecodeFrameBytes(const GifMovie *movie, int index,
                         std::vector<unsigned char> &out) {
    if (movie == nullptr || index < 0 || index >= movie->frameCount) return false;
    out = movie->frames[index].rgba;
    return true;
}
