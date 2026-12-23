#!/usr/bin/env bash
#
# build.sh — rebuild qpic.apk with a 64-bit (arm64-v8a) libqpicjni156.so.
#
# Pipeline:
#   1. Compile the re-implemented native sources with the NDK clang toolchain.
#   2. Link them into libqpicjni156.so for arm64-v8a (Android API 21).
#   3. Merge the new .so into the input APK, preserving every other entry.
#   4. Sign the APK and verify the signature.
#
# Everything is overridable via environment variables (see defaults below).
#
#   ./build.sh                 # uses the defaults below
#   KS_FILE=my-release.jks ... # override signing inputs
#
set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration (override with environment variables)
# ---------------------------------------------------------------------------
PROJECT_DIR="${PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"

# Native sources.
NATIVE_DIR="${NATIVE_DIR:-$PROJECT_DIR/work/native}"
SOURCES=(exif_parser gif_decoder file_utils jni_main)

# NDK / toolchain.
NDK="${NDK:-/opt/android-ndk}"
CLANG="${CLANG:-$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/clang}"
SYSROOT="${SYSROOT:-$NDK/toolchains/llvm/prebuilt/linux-x86_64/sysroot}"
MIN_API="${MIN_API:-21}"                 # app minSdkVersion
TARGET="aarch64-linux-android${MIN_API}"

# C++ standard library, statically linked so the resulting .so is
# self-contained (no runtime dependency on a separately shipped
# libc++_shared.so, which avoids the "cannot locate symbol _ZTI..." dlopen
# failures seen when the C++ runtime is never linked). Derived from $SYSROOT
# so it adapts to whatever NDK path is resolved.
LIBCXX_A="$SYSROOT/usr/lib/aarch64-linux-android/${MIN_API}/libc++.a"
LIBCXXABI_A="$SYSROOT/usr/lib/aarch64-linux-android/libc++abi.a"

# Input / output APK.
IN_APK="${IN_APK:-$PROJECT_DIR/8.5.QuickPic.apk}"
OUT_APK="${OUT_APK:-$PROJECT_DIR/QuickPic_v8.5.apk}"

# Signing. Keystore defaults to the Android debug keystore.
KS_FILE="${KS_FILE:-$HOME/.android/debug.keystore}"
KS_ALIAS="${KS_ALIAS:-androiddebugkey}"
KS_PASS="${KS_PASS:-android}"

# arm64-v8a library name and output path inside the APK.
LIB_NAME="libqpicjni156.so"
LIB_PATH_IN_APK="lib/arm64-v8a/${LIB_NAME}"

echo "==> Project : $PROJECT_DIR"
echo "==> NDK     : $NDK  (clang $CLANG)"
echo "==> Target  : $TARGET  (sysroot $SYSROOT)"
echo "==> Input   : $IN_APK"
echo "==> Output  : $OUT_APK"
echo

# ---------------------------------------------------------------------------
# 1. Compile
# ---------------------------------------------------------------------------
OBJDIR="$(mktemp -d)"
trap 'rm -rf "$OBJDIR"' EXIT

CFLAGS="--target=$TARGET --sysroot=$SYSROOT -fPIC -fexceptions -std=c++17 -g0"
echo "==> Compiling ${#SOURCES[@]} modules"
for src in "${SOURCES[@]}"; do
    echo "    - $src.cpp"
    "$CLANG" $CFLAGS -c "$NATIVE_DIR/$src.cpp" -o "$OBJDIR/$src.o"
done

# ---------------------------------------------------------------------------
# 2. Link shared library
# ---------------------------------------------------------------------------
echo "==> Linking $LIB_NAME (arm64-v8a)"
"$CLANG" --target=$TARGET --sysroot=$SYSROOT -shared -fPIC \
    "$OBJDIR/exif_parser.o" "$OBJDIR/gif_decoder.o" \
    "$OBJDIR/file_utils.o" "$OBJDIR/jni_main.o" \
    "$LIBCXX_A" "$LIBCXXABI_A" \
    -o "$OBJDIR/$LIB_NAME"

LIB_SO="$OBJDIR/$LIB_NAME"
file "$LIB_SO"

# ---------------------------------------------------------------------------
# 3. Merge into APK (deterministic; preserves all other entries)
# ---------------------------------------------------------------------------
echo "==> Merging $LIB_PATH_IN_APK into APK"
python3 - "$IN_APK" "$OUT_APK" "$LIB_SO" "$LIB_PATH_IN_APK" <<'PY'
import sys, zipfile
src, dst, lib_src, lib_name = sys.argv[1:5]
with zipfile.ZipFile(src) as z:
    items = z.infolist()
    already = lib_name in {it.filename for it in items}
    with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as out:
        for it in items:
            if it.filename == lib_name and already:
                continue  # drop the stale copy, re-add fresh below
            out.writestr(it, z.read(it.filename))
        with open(lib_src, "rb") as f:
            data = f.read()
        info = zipfile.ZipInfo(lib_name, date_time=(1980, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o600 << 16
        out.writestr(info, data)
PY

# ---------------------------------------------------------------------------
# 4. Sign + verify
# ---------------------------------------------------------------------------
echo "==> Signing"
apksigner sign --ks "$KS_FILE" \
    --ks-key-alias "$KS_ALIAS" \
    --ks-pass "pass:$KS_PASS" \
    --in "$OUT_APK"

echo "==> Verifying"
apksigner verify -v "$OUT_APK"

echo
echo "==> Done: $OUT_APK"
