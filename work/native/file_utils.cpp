// File-system utilities for the re-implemented libqpicjni156.so.
// Implements the fu* (POSIX file ops) and fs* (filesystem scanner) JNI helpers
// used by com.alensw. The scanner walks the base directory and reports media
// files through a java.lang.reflect.Method captured at creation time.
#include "qpic_internal.h"

#include <sys/stat.h>
#include <sys/statfs.h>
#include <sys/socket.h>
#include <dirent.h>
#include <unistd.h>
#include <fcntl.h>
#include <ctype.h>
#include <string.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdio.h>

#include <jni.h>

// ---------------------------------------------------------------------------
// Global handle tables (int handle -> object). Handles are small positive
// indices so they fit in a 32-bit int on any ABI.
// ---------------------------------------------------------------------------
static std::map<int, ExifData *> g_exif;
static std::map<int, GifMovie *> g_gif;
static std::map<int, unsigned char *> g_gifBuf;
static std::map<int, FsScanner *> g_scanners;
static std::string g_basePath;

std::map<int, ExifData *> &exifHandles() { return g_exif; }
std::map<int, GifMovie *> &gifHandles() { return g_gif; }
std::map<int, unsigned char *> &gifBufferHandles() { return g_gifBuf; }
std::map<int, FsScanner *> &scannerHandles() { return g_scanners; }
const std::string &scanBasePath() { return g_basePath; }
void setScanBasePath(const std::string &path) { g_basePath = path; }

// ---------------------------------------------------------------------------
// fu* helpers
// ---------------------------------------------------------------------------
static long long fileStatSize(const char *path) {
    struct stat st;
    if (path == nullptr || stat(path, &st) != 0) return 0;
    return (long long)st.st_size;
}

static int fileStatTime(const char *path) {
    struct stat st;
    if (path == nullptr || stat(path, &st) != 0) return 0;
    return (int)st.st_mtime;
}

static long long fsAvailBytes(const char *path) {
    if (path == nullptr) return 0;
    struct statfs sf;
    if (statfs(path, &sf) != 0) return 0;
    return (long long)sf.f_bavail * (long long)sf.f_frsize;
}

bool copyFile(const char *src, const char *dst) {
    if (src == nullptr || dst == nullptr) return false;
    FILE *in = fopen(src, "rb");
    if (in == nullptr) return false;
    FILE *out = fopen(dst, "wb");
    if (out == nullptr) { fclose(in); return false; }
    char buf[8192];
    size_t n;
    bool ok = true;
    while ((n = fread(buf, 1, sizeof(buf), in)) > 0) {
        if (fwrite(buf, 1, n, out) != n) ok = false;
    }
    if (ferror(in)) ok = false;
    fclose(in);
    fclose(out);
    return ok;
}

bool copyFd(int infd, int outfd) {
    if (infd < 0 || outfd < 0) return false;
    char buf[8192];
    ssize_t n;
    while ((n = read(infd, buf, sizeof(buf))) > 0) {
        ssize_t off = 0;
        while (off < n) {
            ssize_t w = write(outfd, buf + off, n - off);
            if (w < 0) return false;
            off += w;
        }
    }
    return n == 0;
}

bool hasNoMedia(const char *path) {
    if (path == nullptr) return true;  // missing => "no media"
    struct stat st;
    if (stat(path, &st) != 0) return true;
    if (S_ISDIR(st.st_mode)) return true;  // a directory is not a media file
    std::string p = path;
    size_t dot = p.rfind('.');
    static const char *mediaExts[] = {".jpg", ".jpeg", ".png", ".gif", ".bmp",
                                       ".mp4", ".mov", ".pdf", ".txt", nullptr};
    bool isMedia = false;
    if (dot != std::string::npos && dot < p.size()) {
        for (int i = 0; mediaExts[i]; ++i) {
            size_t el = strlen(mediaExts[i]);
            if (dot + el == p.size() &&
                strcasecmp(p.c_str() + dot, mediaExts[i]) == 0) {
                isMedia = true;
                break;
            }
        }
    }
    return !isMedia;
}

bool socketPair(const char *pathA, const char *pathB) {
    int sv[2];
    if (socketpair(AF_UNIX, SOCK_STREAM, 0, sv) != 0) return false;
    int a = sv[0], b = sv[1];
    bool ok = true;
    if (pathA != nullptr) {
        FILE *f = fopen(pathA, "wb");
        if (f) { fprintf(f, "%d", a); fclose(f); } else ok = false;
    }
    if (pathB != nullptr) {
        FILE *f = fopen(pathB, "wb");
        if (f) { fprintf(f, "%d", b); fclose(f); } else ok = false;
    }
    close(a);
    close(b);
    return ok;
}

// ---------------------------------------------------------------------------
// Scanner: filesystem walk + reflective callback
// ---------------------------------------------------------------------------
static bool isImageExt(const std::string &name) {
    static const char *ex[] = {".jpg", ".jpeg", ".png", ".gif", ".bmp",
                                ".webp", ".heic", nullptr};
    size_t dot = name.rfind('.');
    if (dot == std::string::npos) return false;
    std::string ext = name.substr(dot);
    for (int i = 0; ex[i]; ++i) {
        size_t el = strlen(ex[i]);
        if (dot + el == name.size() &&
            strcasecmp(ext.c_str(), ex[i]) == 0) return true;
    }
    return false;
}


// Resolve the java.io.File path of the Folder instance passed to the scanner
// (com.alensw.a.e extends java.io.File, so getPath() is inherited).
static std::string resolveFolderPath(JNIEnv *env, jobject folder) {
    std::string result;
    jclass fileClass = env->FindClass("java/io/File");
    if (fileClass == nullptr) return result;
    jmethodID getPath = env->GetMethodID(fileClass, "getPath", "()Ljava/lang/String;");
    if (getPath == nullptr) return result;
    jstring js = (jstring)env->CallObjectMethod(folder, getPath);
    if (js != nullptr) {
        const char *p = env->GetStringUTFChars(js, nullptr);
        if (p != nullptr) { result = p; env->ReleaseStringUTFChars(js, p); }
        env->DeleteLocalRef(js);
    }
    return result;
}

// Match a file name's extension against the scanner's extension map, which the
// app builds in the form "/I<ext>/I<ext>.../V<ext>..." ('I' = image,
// 'V' = video). Returns the matching type char, or 0 when unmatched.
static char extTypeOf(const std::string &name, const FsScanner *sc) {
    size_t dot = name.rfind('.');
    if (dot == std::string::npos || dot + 1 >= name.size()) return 0;
    std::string ext = name.substr(dot + 1);
    for (size_t i = 0; i < ext.size(); ++i)
        ext[i] = (char)tolower((unsigned char)ext[i]);
    const std::string &e = sc->extensions;
    for (size_t i = 0; i < e.size(); ) {
        if (e[i] == '/') { ++i; continue; }
        char t = e[i];
        size_t j = i + 1;
        while (j < e.size() && e[j] != '/') ++j;
        std::string tok = e.substr(i + 1, j - (i + 1));
        for (size_t k = 0; k < tok.size(); ++k)
            tok[k] = (char)tolower((unsigned char)tok[k]);
        if (tok == ext) return t;
        i = j;
    }
    if (isImageExt(name)) return 'I';
    return 0;
}

// Invoke Folder.add(char type, int sizeKB, long sizeBytes, String name).
static void reportEntry(JNIEnv *env, jobject folder, jmethodID addId,
                        char type, int flags, long id, const char *name) {
    jstring js = env->NewStringUTF(name);
    env->CallVoidMethod(folder, addId, (jchar)type, (jint)flags, (jlong)id, js);
    if (env->ExceptionOccurred()) {
        env->ExceptionDescribe();
        env->ExceptionClear();
    }
    env->DeleteLocalRef(js);
}

extern "C" {

JNIEXPORT jlong JNICALL
Java_com_alensw_jni_JniUtils_fuGetFileSize(JNIEnv *env, jclass, jstring path) {
    const char *p = env->GetStringUTFChars(path, nullptr);
    long long s = fileStatSize(p);
    env->ReleaseStringUTFChars(path, p);
    return (jlong)s;
}

JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_fuGetFileTime(JNIEnv *env, jclass, jstring path) {
    const char *p = env->GetStringUTFChars(path, nullptr);
    int t = fileStatTime(p);
    env->ReleaseStringUTFChars(path, p);
    return t;
}

JNIEXPORT jlong JNICALL
Java_com_alensw_jni_JniUtils_fuGetAvailBytes(JNIEnv *env, jclass, jstring path) {
    const char *p = env->GetStringUTFChars(path, nullptr);
    long long b = fsAvailBytes(p);
    env->ReleaseStringUTFChars(path, p);
    return (jlong)b;
}

JNIEXPORT jboolean JNICALL
Java_com_alensw_jni_JniUtils_fuCopyFile(JNIEnv *env, jclass, jstring a, jstring b) {
    const char *pa = env->GetStringUTFChars(a, nullptr);
    const char *pb = env->GetStringUTFChars(b, nullptr);
    bool ok = copyFile(pa, pb);
    env->ReleaseStringUTFChars(a, pa);
    env->ReleaseStringUTFChars(b, pb);
    return ok;
}

JNIEXPORT jboolean JNICALL
Java_com_alensw_jni_JniUtils_fuCopyFD(JNIEnv *env, jclass, jint infd, jint outfd) {
    return copyFd((int)infd, (int)outfd);
}

JNIEXPORT jboolean JNICALL
Java_com_alensw_jni_JniUtils_fuHasNoMedia(JNIEnv *env, jclass, jstring path) {
    const char *p = env->GetStringUTFChars(path, nullptr);
    bool r = hasNoMedia(p);
    env->ReleaseStringUTFChars(path, p);
    return r;
}

JNIEXPORT jboolean JNICALL
Java_com_alensw_jni_JniUtils_fuSocketPair(JNIEnv *env, jclass, jstring a, jstring b) {
    const char *pa = env->GetStringUTFChars(a, nullptr);
    const char *pb = env->GetStringUTFChars(b, nullptr);
    bool r = socketPair(pa, pb);
    env->ReleaseStringUTFChars(a, pa);
    env->ReleaseStringUTFChars(b, pb);
    return r;
}

JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_fsCreateScanner(JNIEnv *env, jclass, jobject method) {

    // The Folder.add method is resolved to a jmethodID at scan time.
    (void)method;
    FsScanner *sc = new FsScanner();

    int handle = allocHandle(g_scanners);
    g_scanners[handle] = sc;
    return handle;
}

JNIEXPORT void JNICALL
Java_com_alensw_jni_JniUtils_fsInitExtensions(JNIEnv *env, jclass, jint handle, jstring exts) {
    auto it = g_scanners.find(handle);
    if (it == g_scanners.end()) return;
    const char *e = env->GetStringUTFChars(exts, nullptr);
    it->second->extensions = e;
    env->ReleaseStringUTFChars(exts, e);
}

JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_fsScanFolders(JNIEnv *env, jclass, jint handle, jobject cb, jint arg) {
    (void)arg;
    auto it = g_scanners.find(handle);
    if (it == g_scanners.end()) return 0;
    std::string dir = resolveFolderPath(env, cb);
    if (dir.empty()) return 0;
    jmethodID addId = env->GetMethodID(env->GetObjectClass(cb), "a", "(CIJLjava/lang/String;)V");
    if (addId == nullptr) return 0;
    DIR *d = opendir(dir.c_str());
    if (d == nullptr) return 0;
    FsScanner *sc = it->second;
    long count = 0;
    struct dirent *ent;
    while (!sc->cancelled && (ent = readdir(d)) != nullptr) {
        if (strcmp(ent->d_name, ".") == 0 || strcmp(ent->d_name, "..") == 0)
            continue;
        std::string full = dir + "/" + ent->d_name;
        struct stat st;
        if (stat(full.c_str(), &st) != 0) continue;
        if (!S_ISDIR(st.st_mode)) continue;
        // type 0x44 -> Folder.add creates a nested Folder (sub-directory).
        reportEntry(env, cb, addId, (char)0x44, 0, (long)st.st_size, ent->d_name);
        count++;
    }
    closedir(d);
    return (jint)count;
}

JNIEXPORT jint JNICALL
Java_com_alensw_jni_JniUtils_fsScanPictures(JNIEnv *env, jclass, jint handle, jobject cb, jint arg) {
    (void)arg;
    auto it = g_scanners.find(handle);
    if (it == g_scanners.end()) return 0;
    std::string dir = resolveFolderPath(env, cb);
    if (dir.empty()) return 0;
    jmethodID addId = env->GetMethodID(env->GetObjectClass(cb), "a", "(CIJLjava/lang/String;)V");
    if (addId == nullptr) return 0;
    DIR *d = opendir(dir.c_str());
    if (d == nullptr) return 0;
    FsScanner *sc = it->second;
    long count = 0;
    struct dirent *ent;
    while (!sc->cancelled && (ent = readdir(d)) != nullptr) {
        if (strcmp(ent->d_name, ".") == 0 || strcmp(ent->d_name, "..") == 0)
            continue;
        char type = extTypeOf(ent->d_name, sc);
        if (type == 0) continue;
        std::string full = dir + "/" + ent->d_name;
        struct stat st;
        if (stat(full.c_str(), &st) != 0) continue;
        if (!S_ISREG(st.st_mode)) continue;
        // Folder.add(type='I'/'V', sizeKB, sizeBytes, entryName).
        reportEntry(env, cb, addId, type, (int)(st.st_size / 1000),
                    (long)st.st_size, ent->d_name);
        count++;
    }
    closedir(d);
    return (jint)count;
}

JNIEXPORT void JNICALL
Java_com_alensw_jni_JniUtils_fsDestroyScanner(JNIEnv *env, jclass, jint handle) {
    auto it = g_scanners.find(handle);
    if (it == g_scanners.end()) return;
    g_scanners.erase(it);
    delete it->second;
}

JNIEXPORT void JNICALL
Java_com_alensw_jni_JniUtils_fsCancelScan(JNIEnv *env, jclass, jint handle, jboolean flag) {
    auto it = g_scanners.find(handle);
    if (it == g_scanners.end()) return;
    it->second->cancelled = flag ? 1 : 0;
}

} // extern "C"
