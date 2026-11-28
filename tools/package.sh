#!/bin/bash
# Assembles the PortMaster package (dist/freespaceopen.zip) from the build outputs and the files in port/.
# Run after: tools/setup-toolchain.sh, tools/build-sdl3.sh, tools/build-ffmpeg-slim.sh, ./configure.sh && cmake --build build
set -euo pipefail
W=$(cd "$(dirname "$0")/.." && pwd)
TC=$W/toolchain
OUT=$W/dist/package
export LD_LIBRARY_PATH=$TC/cross/usr/lib/x86_64-linux-gnu
STRIP=$TC/cross/usr/bin/aarch64-linux-gnu-strip

rm -rf "$W/dist"; mkdir -p "$OUT/freespaceopen/libs.aarch64" "$OUT/freespaceopen/licenses"
G=$OUT/freespaceopen

# files that are written by hand
cp "$W/port/Freespace Open.sh" "$W/port/port.json" "$W/port/gameinfo.xml" "$W/port/README.md" "$OUT/"
cp "$W/port/freespaceopen/fso.gptk" "$G/"
cp -r "$W/port/freespaceopen/handheld" "$G/"
[ -f "$W/port/freespaceopen/screenshot.jpg" ] && cp "$W/port/freespaceopen/screenshot.jpg" "$G/" || echo "note: no screenshot.jpg yet"
[ -f "$W/port/screenshot.jpg" ] && cp "$W/port/screenshot.jpg" "$OUT/"

# the engine
cp "$W/build/bin/fs2_open_26_3_0_arm64" "$G/fs2_open.aarch64"
$STRIP "$G/fs2_open.aarch64"

# bundled libraries, named after their sonames (no symlinks: they do not survive every unzip)
copy_lib() { # <file in the sysroot> <soname>
  cp -L "$1" "$G/libs.aarch64/$2"; $STRIP --strip-unneeded "$G/libs.aarch64/$2"
}
copy_lib "$TC/sysroot/opt/sdl3-mali/lib/libSDL3.so.0.4.18" libSDL3.so.0
for l in libavcodec.so.60 libavformat.so.60 libavutil.so.58 libswresample.so.4 libswscale.so.7; do
  copy_lib "$TC/sysroot/opt/ffmpeg-slim/lib/$l" "$l"
done
copy_lib "$TC/sysroot/usr/lib/aarch64-linux-gnu/libjpeg.so.62" libjpeg.so.62

# licenses
L=$G/licenses
cp "$W/src/Copying.md" "$L/FreespaceOpen-Copying.md"
cp "$W/src/Unlicense.md" "$L/FreespaceOpen-Unlicense.md"
cp "$W/sdl3-src/LICENSE.txt" "$L/SDL3-LICENSE.txt"
cp "$TC/src/ffmpeg-6.1.2/COPYING.LGPLv2.1" "$L/FFmpeg-COPYING.LGPLv2.1"
cp "$TC/sysroot/usr/share/doc/libjpeg62-turbo/copyright" "$L/libjpeg-turbo-copyright" 2>/dev/null || true
cat > "$L/SOURCES.txt" <<'S'
Freespace Open  https://github.com/scp-fs2open/fs2open.github.com  (with the changes on https://github.com/eturpin/fs2open.github.com branch gles-handheld)
SDL3 3.4.18     https://github.com/libsdl-org/SDL  (plus patches/sdl3 of https://github.com/eturpin/fso-handheld: Mali fbdev video driver)
FFmpeg 6.1.2    https://ffmpeg.org/releases/ffmpeg-6.1.2.tar.xz  (LGPL build, configure line in tools/build-ffmpeg-slim.sh)
libjpeg-turbo   https://libjpeg-turbo.org/
S

python3 - "$OUT" "$W/dist/freespaceopen.zip" <<'PY'
import os, sys, zipfile
src, dst = sys.argv[1:3]
with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
    for root, _, files in sorted(os.walk(src)):
        for name in sorted(files):
            path = os.path.join(root, name)
            info = zipfile.ZipInfo.from_file(path, os.path.relpath(path, src))  # keeps the executable bit
            info.compress_type = zipfile.ZIP_DEFLATED
            with open(path, "rb") as f:
                z.writestr(info, f.read())
PY
echo "package: $W/dist/freespaceopen.zip ($(du -h "$W/dist/freespaceopen.zip" | cut -f1))"
( cd "$OUT" && find . -type f | sort | sed 's|^\./||' )
