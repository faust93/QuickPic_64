// JNI layer for the re-implemented libqpicjni156.so.
// Exposes the exact 33 exported symbols that com.alensw.jni.JniUtils declares,
// so the app's smali needs no changes. Handles are small int indices into the
// global tables declared in qpic_internal.h (64-bit safe, unlike raw pointers).
#include "qpic_internal.h"

#include <unistd.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#include <jni.h>
#include <vector>
#include <algorithm>
#include <utility>

namespace {

const size_t kMaxFdRead = 32 * 1024 * 1024;
// Read the file descriptor's contents without disturbing its seek offset.
// The offset is advanced by hand (the previous version repeatedly read from
// offset 0 and looped forever) and capped at kMaxFdRead bytes. When
// `jpegOnly` is set and the file does not start with a JPEG SOI marker, only
// the first chunk is read since EXIF (APP1) is JPEG-only.
bool readFd(int fd, std::vector<unsigned char> &out, bool jpegOnly = false) {
    if (fd < 0) return false;
    out.clear();
    struct stat st;
    size_t limit = kMaxFdRead;
    if (fstat(fd, &st) == 0 && S_ISREG(st.st_mode) && st.st_size > 0) {
        if ((size_t)st.st_size < limit) limit = (size_t)st.st_size;
    }
    out.reserve(limit < 65536 ? limit : 65536);
    char buf[65536];
    size_t off = 0;
    while (off < limit) {
        size_t want = sizeof(buf);
        if (want > limit - off) want = limit - off;
        ssize_t n = pread(fd, buf, want, (off_t)off);
        if (n <= 0) break;
        out.insert(out.end(), buf, buf + n);
        off += (size_t)n;
        if (jpegOnly && out.size() >= 2 &&
            !(out[0] == 0xFF && out[1] == 0xD8)) {
            break;
        }
    }
    return !out.empty();
}

// EXIF exifGetValue auto-detection
// library's dispatch): BYTE/SHORT/LONG/SLONG/WORD/DWORD -> Integer,
// RATIONAL/SRATIONAL -> Double, ASCII -> byte[], else null.
enum RetType { RET_NULL, RET_INT, RET_DOUBLE, RET_BYTES };
static RetType detectType(int dt) {
    switch (dt) {
        case ET_BYTE: return RET_INT;
        case ET_ASCII: return RET_BYTES;
        case ET_SHORT: case ET_LONG: case ET_SLONG: case ET_WORD: case ET_DWORD:
            return RET_INT;
        case ET_RATIONAL: case ET_SRATIONAL: return RET_DOUBLE;
        default:
            return (dt >= 8) ? RET_INT : RET_NULL;
    }
}

// Map an exifGet3RealValue selector to the GPS tag that holds 3 rationals.
// The app passes the GPS tag id directly: 2=GPSLatitude, 4=GPSLongitude,
// 7=GPSTimeStamp.
static unsigned short threeRealTag(int infoType) {
    switch (infoType) {
        case 2: return 0x0002;  // GPSLatitude  (3 rationals: deg, min, sec)
        case 4: return 0x0004;  // GPSLongitude (3 rationals: deg, min, sec)
        case 7: return 0x0007;  // GPSTimeStamp (3 rationals: hour, min, sec)
        default: return 0;
    }
}

// Scale-fit RGBA (fw*fh) into an ARGB int[] of (tw*th) via nearest-neighbour.
void scaleIntoArgb(const unsigned char *rgba, int fw, int fh,
                   int *argb, int tw, int th) {
    for (int y = 0; y < th; ++y) {
        int sy = (fh == th) ? y : (int)((long)y * fh / th);
        if (sy >= fh) sy = fh - 1;
        for (int x = 0; x < tw; ++x) {
            int sx = (fw == tw) ? x : (int)((long)x * fw / tw);
            if (sx >= fw) sx = fw - 1;
            int src = (sy * fw + sx) * 4;
            unsigned char a = rgba[src + 3];
            int R = rgba[src + 0], G = rgba[src + 1], B = rgba[src + 2];
            argb[y * tw + x] = (a << 24) | (R << 16) | (G << 8) | B;
        }
    }
}

}  // namespace

extern "C" {

namespace {
// Box a primitive into java/lang/Integer or java/lang/Double, matching the
// types the app's check-cast expects from exifGetValue.
jobject boxInteger(JNIEnv *env, int v) {
    static jclass cls = nullptr;
    static jmethodID cid = nullptr;
    if (cid == nullptr) {
        jclass local = env->FindClass("java/lang/Integer");
        if (local) {
            cls = (jclass)env->NewGlobalRef(local);
            env->DeleteLocalRef(local);
            if (cls) cid = env->GetMethodID(cls, "<init>", "(I)V");
        }
    }
    return (cls && cid) ? env->NewObject(cls, cid, v) : nullptr;
}
jobject boxDouble(JNIEnv *env, double v) {
    static jclass cls = nullptr;
    static jmethodID cid = nullptr;
    if (cid == nullptr) {
        jclass local = env->FindClass("java/lang/Double");
        if (local) {
            cls = (jclass)env->NewGlobalRef(local);
            env->DeleteLocalRef(local);
            if (cls) cid = env->GetMethodID(cls, "<init>", "(D)V");
        }
    }
    return (cls && cid) ? env->NewObject(cls, cid, v) : nullptr;
}
jmethodID getWidthId(JNIEnv *env) {
    static jmethodID id = nullptr;
    if (id == nullptr) {
        jclass bm = env->FindClass("android/graphics/Bitmap");
        if (bm) {
            id = env->GetMethodID(bm, "getWidth", "()I");
            env->DeleteLocalRef(bm);
        }
    }
    return id;
}
jmethodID getHeightId(JNIEnv *env) {
    static jmethodID id = nullptr;
    if (id == nullptr) {
        jclass bm = env->FindClass("android/graphics/Bitmap");
        if (bm) {
            id = env->GetMethodID(bm, "getHeight", "()I");
            env->DeleteLocalRef(bm);
        }
    }
    return id;
}
} // anon


// ===========================================================================
// EXIF
// ===========================================================================
JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_exifOpenFD(JNIEnv *env, jclass, jint fd, jboolean flag) {
    (void)flag;
    std::vector<unsigned char> bytes;
    if (!readFd((int)fd, bytes, true)) return 0;
    ExifData *data = new ExifData();
    exifParse(bytes.data(), bytes.size(), data);
    data->rawData = std::move(bytes);
    int handle = allocHandle(exifHandles());
    exifHandles()[handle] = data;
    return handle;
}

JNIEXPORT void JNICALL
Java_com_alensw_jni_JniUtils_exifClose(JNIEnv *env, jclass, jint handle) {
    auto it = exifHandles().find(handle);
    if (it == exifHandles().end()) return;
    delete it->second;
    exifHandles().erase(it);
}

JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_exifGetInfo(JNIEnv *env, jclass, jint handle, jint infoType) {
    auto it = exifHandles().find(handle);
    if (it == exifHandles().end()) return 0;
    const ExifData *d = it->second;
    switch ((int)infoType) {
        case 1: return d->imageWidth;
        case 2: return d->imageHeight;
        case 3: return d->orientation > 0 ? d->orientation : 1;
        case 4: {  // display rotation in degrees derived from orientation
            switch (d->orientation) {
                case 3: case 4: return 180;
                case 5: case 6: return 90;
                case 7: case 8: return 270;
                default: return 0;
            }
        }
        case 0x0a: return d->isPanorama ? 1 : 0;          // Google Photo Sphere (XMP)
        case 0x0b: return (int)!d->entries.empty();       // has EXIF data
        default: return 0;
    }
}

JNIEXPORT jobject JNICALL
Java_com_alensw_jni_JniUtils_exifGetValue(JNIEnv *env, jclass, jint handle,
                                          jint infoType, jint type) {
    (void)type;
    auto it = exifHandles().find(handle);
    if (it == exifHandles().end()) return nullptr;
    const ExifData *d = it->second;

    // infoType is the EXIF tag id. Note: ids 1 and 2 are GPSLatitudeRef and
    // GPSLatitude in the GPS IFD, so they must not be remapped.
    unsigned short tag = (unsigned short)infoType;
    const ExifEntry *e = exifFind(d, tag);
    if (e == nullptr) return nullptr;

    RetType rt = detectType(e->type);
    switch (rt) {
        case RET_INT: {
            long v = exifGetInteger(d, tag, 0);
            return boxInteger(env, (int)v);
        }
        case RET_DOUBLE: {
            double v = exifGetRational(d, tag, 0);
            return boxDouble(env, v);
        }
        case RET_BYTES: {
            jbyteArray arr = env->NewByteArray((jsize)e->raw.size());
            if (arr != nullptr)
                env->SetByteArrayRegion(arr, 0, (jsize)e->raw.size(),
                                          reinterpret_cast<const jbyte *>(e->raw.data()));
            return arr;
        }
        default:
            return nullptr;
    }
}

JNIEXPORT jdoubleArray JNICALL
Java_com_alensw_jni_JniUtils_exifGet3RealValue(JNIEnv *env, jclass, jint handle,
                                                 jint infoType, jint type) {
    (void)type;
    auto x = exifHandles().find(handle);
    if (x == exifHandles().end()) return nullptr;
    const ExifData *d = x->second;
    unsigned short tag = threeRealTag((int)infoType);
    if (tag == 0) return nullptr;

    jdoubleArray arr = env->NewDoubleArray(3);
    if (arr == nullptr) return nullptr;
    jdouble out[3] = {0.0, 0.0, 0.0};
    for (int i = 0; i < 3; ++i)
        out[i] = exifGetRational(d, tag, i);
    env->SetDoubleArrayRegion(arr, 0, 3, out);
    return arr;
}

JNIEXPORT jbyteArray JNICALL
Java_com_alensw_jni_JniUtils_exifGetThumbnail(JNIEnv *env, jclass, jint handle) {
    auto it = exifHandles().find(handle);
    if (it == exifHandles().end()) return nullptr;
    const ExifData *d = it->second;
    const std::vector<unsigned char> &thumb = d->thumbData;
    jbyteArray arr = env->NewByteArray((jsize)thumb.size());
    if (arr != nullptr && !thumb.empty())
        env->SetByteArrayRegion(arr, 0, (jsize)thumb.size(),
                                reinterpret_cast<const jbyte *>(thumb.data()));
    return arr;
}

JNIEXPORT jboolean JNICALL
Java_com_alensw_jni_JniUtils_exifSaveTo(JNIEnv *env, jclass, jint handle, jint fd) {
    auto it = exifHandles().find(handle);
    if (it == exifHandles().end()) return JNI_FALSE;
    // Rewrite the original JPEG bytes back through the fd (best-effort).
    ExifData *d = it->second;
    if (fd < 0 || d->rawData.empty()) return JNI_FALSE;
    size_t off = 0;
    while (off < d->rawData.size()) {
        ssize_t w = write((int)fd, d->rawData.data() + off, d->rawData.size() - off);
        if (w < 0) return JNI_FALSE;
        off += (size_t)w;
    }
    return JNI_TRUE;
}

JNIEXPORT jboolean JNICALL
Java_com_alensw_jni_JniUtils_exifSetDegrees(JNIEnv *env, jclass, jint handle, jint degrees) {
    auto it = exifHandles().find(handle);
    if (it == exifHandles().end()) return JNI_FALSE;
    it->second->rotationDeg = (int)degrees;
    return JNI_TRUE;
}

// ===========================================================================
// GIF
// ===========================================================================
JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_gifOpenFD(JNIEnv *env, jclass, jint fd, jboolean flag) {
    (void)flag;
    std::vector<unsigned char> bytes;
    if (!readFd((int)fd, bytes)) return 0;
    GifMovie *movie = new GifMovie();
    if (!gifParse(bytes.data(), bytes.size(), movie)) { delete movie; return 0; }
    int handle = allocHandle(gifHandles());
    gifHandles()[handle] = movie;
    return handle;
}

JNIEXPORT void JNICALL
Java_com_alensw_jni_JniUtils_gifClose(JNIEnv *env, jclass, jint handle) {
    auto it = gifHandles().find(handle);
    if (it == gifHandles().end()) return;
    delete it->second;
    gifHandles().erase(it);
}

JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_gifGetImageWidth(JNIEnv *env, jclass, jint handle) {
    auto it = gifHandles().find(handle);
    return it == gifHandles().end() ? 0 : it->second->width;
}

JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_gifGetImageHeight(JNIEnv *env, jclass, jint handle) {
    auto it = gifHandles().find(handle);
    return it == gifHandles().end() ? 0 : it->second->height;
}

JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_gifGetFrameCount(JNIEnv *env, jclass, jint handle) {
    auto it = gifHandles().find(handle);
    return it == gifHandles().end() ? 0 : it->second->frameCount;
}

JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_gifGetDuration(JNIEnv *env, jclass, jint handle) {
    auto it = gifHandles().find(handle);
    return it == gifHandles().end() ? 0 : it->second->duration;
}

JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_gifAllocBuffer(JNIEnv *env, jclass, jint size) {
    if (size <= 0) return 0;
    unsigned char *buf = (unsigned char *)malloc((size_t)size);
    if (buf == nullptr) return 0;
    int handle = allocHandle(gifBufferHandles());
    gifBufferHandles()[handle] = buf;
    return handle;
}

JNIEXPORT void JNICALL
Java_com_alensw_jni_JniUtils_gifFreeBuffer(JNIEnv *env, jclass, jint handle) {
    auto it = gifBufferHandles().find(handle);
    if (it == gifBufferHandles().end()) return;
    free(it->second);
    gifBufferHandles().erase(it);
}

JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_gifDecodeFrame(JNIEnv *env, jclass, jint handle,
                                            jint frameIndex, jint bufferHandle) {
    auto m = gifHandles().find(handle);
    if (m == gifHandles().end() || frameIndex < 0 || frameIndex >= m->second->frameCount)
        return 0;
    std::vector<unsigned char> rgba;
    if (!gifDecodeFrameBytes(m->second, (int)frameIndex, rgba)) return 0;
    auto b = gifBufferHandles().find((int)bufferHandle);
    if (b != gifBufferHandles().end()) {
        unsigned char *dst = (unsigned char *)b->second;
        if (dst != nullptr)
            memcpy(dst, rgba.data(), rgba.size());
    }
    return 1;
}

JNIEXPORT jboolean JNICALL
Java_com_alensw_jni_JniUtils_gifSetBkColor(JNIEnv *env, jclass, jint handle, jint color) {
    auto it = gifHandles().find(handle);
    if (it == gifHandles().end()) return JNI_FALSE;
    GifMovie *m = it->second;
    m->bgR = color & 0xff;
    m->bgG = (color >> 8) & 0xff;
    m->bgB = (color >> 16) & 0xff;
    m->bgA = (color >> 24) & 0xff;
    return JNI_TRUE;
}

// Shared draw core: composite `frameIndex` and scale-fit into `target` int[].
// Returns true if the frame was drawn.
static bool drawFrameToArgb(GifMovie *movie, int frameIndex, int tw, int th,
                            int *target) {
    if (movie == nullptr || frameIndex < 0 || frameIndex >= movie->frameCount)
        return false;
    std::vector<unsigned char> rgba;
    if (!gifDecodeFrameBytes(movie, frameIndex, rgba)) return false;
    int fw = movie->frames[frameIndex].width;
    int fh = movie->frames[frameIndex].height;
    if (fw <= 0 || fh <= 0) return false;
    if (target != nullptr) {
        scaleIntoArgb(rgba.data(), fw, fh, target, tw, th);
    } else {
        std::vector<int> tmp((size_t)fw * fh);
        scaleIntoArgb(rgba.data(), fw, fh, tmp.data(), tw, th);
        for (size_t i = 0; i < tmp.size(); ++i) target[i] = tmp[i];
    }
    return true;
}

JNIEXPORT jboolean JNICALL
Java_com_alensw_jni_JniUtils_gifDrawFrame(JNIEnv *env, jclass, jint handle,
                                          jint a, jint b, jobject bitmap) {
    auto it = gifHandles().find(handle);
    if (it == gifHandles().end()) return JNI_FALSE;
    GifMovie *movie = it->second;
    if (a < 0 || a >= movie->frameCount) return JNI_FALSE;

    int tw = env->CallIntMethod(bitmap, getWidthId(env));
    int th = env->CallIntMethod(bitmap, getHeightId(env));
    if (tw <= 0 || th <= 0) return JNI_FALSE;

    std::vector<int> pixels((size_t)tw * th, 0);
    drawFrameToArgb(movie, (int)a, tw, th, pixels.data());

    jintArray arr = env->NewIntArray((jsize)tw * th);
    if (arr == nullptr) return JNI_FALSE;
    env->SetIntArrayRegion(arr, 0, (jsize)pixels.size(), pixels.data());

    jclass bm = env->GetObjectClass(bitmap);
    jmethodID setPixels = env->GetMethodID(bm, "setPixels",
                                           "([IIII)V");
    env->CallVoidMethod(bitmap, setPixels, arr, 0, tw, 0, 0);
    return JNI_TRUE;
}

JNIEXPORT jboolean JNICALL
Java_com_alensw_jni_JniUtils_gifDrawFrame2(JNIEnv *env, jclass, jint handle,
                                           jint a, jint b, jintArray arr) {
    auto it = gifHandles().find(handle);
    if (it == gifHandles().end()) return JNI_FALSE;
    GifMovie *movie = it->second;
    if (a < 0 || a >= movie->frameCount) return JNI_FALSE;

    jsize len = env->GetArrayLength(arr);
    int tw = 0, th = 0;
    if (len > 0) {
        // len == w*h; take square root approximation by using stored dims.
        tw = movie->width;
        th = movie->height;
        if (tw * th != (int)len) {
            for (int i = 1; i <= 4096; ++i)
                if (i * i >= len) { th = i; tw = len / i; break; }
        }
    }
    if (tw <= 0 || th <= 0) return JNI_FALSE;

    jint *dst = env->GetIntArrayElements(arr, JNI_FALSE);
    if (dst == nullptr) return JNI_FALSE;
    drawFrameToArgb(movie, (int)a, tw, th, dst);
    env->ReleaseIntArrayElements(arr, dst, JNI_FALSE);
    return JNI_TRUE;
}

// ===========================================================================
// init (called from the static initializer)
// ===========================================================================
JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_init(JNIEnv *env, jclass, jstring path) {
    const char *p = env->GetStringUTFChars(path, nullptr);
    if (p != nullptr) {
        setScanBasePath(p);
        env->ReleaseStringUTFChars(path, p);
    }
    return 1;
}

} // extern "C"
