# QuickPic 8.5 — arm64-v8a port

Re-implementation of QuickPic's 32-bit native library `libqpicjni156.so`
(`com.alensw.PicFolder`, version 8.5) for **arm64-v8a**, so the app runs on
64-bit-only Android devices (tested on Android 16 / API 37).

The library implements all 34 JNI entry points declared in
`com.alensw.jni.JniUtils` (EXIF, GIF, filesystem scanner, file utilities).
It is statically linked against `libc++`/`libc++abi` and is self-contained —
its only `DT_NEEDED` entries are `libdl.so` and `libc.so`.

## Layout

```
build.sh                Build pipeline: compile/link .so, merge into APK, sign
work/native/            Native C++ sources
  jni_main.cpp            JNI layer (EXIF/GIF/file-utility bindings)
  exif_parser.cpp         JPEG EXIF (TIFF/IFD/GPS) + XMP panorama parser
  gif_decoder.cpp         GIF parser / LZW frame decoder
  file_utils.cpp          POSIX file helpers + Folder scanner
  qpic_internal.h         Shared structs, handle tables
work/source/            apktool-decoded APK (smali, resources, manifest)
  original/               Original manifest/signature files
work/so.dis, x86.dis    Disassembly of the original 32-bit libraries (ARM/x86)
QuickPic_v8.5.apk       Built, signed output APK
```

## Building

Requirements: Android NDK at `/opt/android-ndk`, `apksigner`, Python 3,
`apktool` (only if you rebuild the smali), and a debug keystore
(`~/.android/debug.keystore` by default).

```bash
# 1. (Optional) rebuild the APK from the patched smali/resources
apktool b work/source -o 8.5.QuickPic.apk

# 2. Compile the native lib, merge it into the APK, sign and verify
./build.sh
```

`build.sh` defaults to input `8.5.QuickPic.apk` and output
`QuickPic_v8.5.apk`; override with `IN_APK=... OUT_APK=...` or other
environment variables (see the top of the script).

```bash
adb install -r QuickPic_v8.5.apk
```

## Implementation notes

- **Handles**: int handles into global maps; `0` is reserved as the app's null
  sentinel.
- **Scanner** (`fsCreateScanner` / `fsScanPictures` / `fsScanFolders`):
  scans the `Folder` instance's own `getPath()` non-recursively and invokes
  `com.alensw.a.e.a(CIJLjava/lang/String;)V` — `(char type, int sizeKB,
  long sizeBytes, String name)`. `type == 0x44` adds a subfolder; `'I'`/`'V'`
  match image/video extensions parsed from the `/I<ext>/V<ext>` extension map.
- **EXIF**: JPEG APP1 TIFF parser (little/big endian, IFD0/Exif/GPS/IFD1),
  GPS lat/lon/time rationals + refs, orientation/rotation, embedded JPEG
  thumbnail, and Google Photo Sphere panorama detection
  (`http://ns.google.com/photos/1.0/panorama/` in XMP, returned by
  `exifGetInfo(0xa)`).
- **Fixes in the port**:
  - `readFd` advances the `pread` offset (the original re-read offset 0 in a
    loop, causing ANRs and never-generated thumbnails) and caps reads at
    32 MB.
  - Cached `jclass` references are global refs (avoids stale local-ref
    crashes in boxing helpers).
  - `ui/activity/a.smali`: local videos are opened via the app's FileProvider
    `content://` URI with `FLAG_GRANT_READ_URI_PERMISSION` instead of a
    `file://` URI (avoids `FileUriExposedException` on targetSdk ≥ 24 and lets
    the system chooser share the video with other apps).
