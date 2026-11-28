#!/bin/bash
# Reproducibly builds the aarch64 cross toolchain + Debian bookworm arm64 sysroot (glibc 2.36)
# used to build FreeSpace Open for Allwinner H700 handhelds (RG40XX H etc). Needs no root.
# Output: $TC (default: <repo>/toolchain)   ->  $TC/cross  $TC/sysroot  $TC/qemu
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
TC=${TC:-$HERE/../toolchain}; mkdir -p "$TC"/{idx,debs}; TC=$(cd "$TC" && pwd)
export DEBIAN_CACHE=$TC
M=http://deb.debian.org/debian
for a in amd64 arm64; do [ -f "$TC/idx/Packages-$a.xz" ] || curl -sfL $M/dists/bookworm/main/binary-$a/Packages.xz -o "$TC/idx/Packages-$a.xz"; done
[ -f "$TC/idx/Packages-sec-arm64.xz" ] || curl -sfL http://deb.debian.org/debian-security/dists/bookworm-security/main/binary-arm64/Packages.xz -o "$TC/idx/Packages-sec-arm64.xz"
fetch() { python3 -I "$HERE/fetch_debs.py" "$@"; }

# Target sysroot: glibc dev files, libstdc++, SDL2, EGL/GLES headers, audio, image, ffmpeg dev, X11 dev (for SDL headers)
fetch "$TC/sysroot" arm64 libc6-dev libstdc++-12-dev libgcc-12-dev libsdl2-dev libopenal-dev libegl-dev libgles-dev libgles2 libegl1 \
  libogg-dev libvorbis-dev libpng-dev libjpeg-dev zlib1g-dev libasound2-dev libdrm-dev libgbm-dev libx11-dev liblua5.3-dev \
  libavcodec-dev libavformat-dev libavutil-dev libswscale-dev libswresample-dev libopenal1

# Host-side cross compiler (GCC 12 targeting aarch64); drop libs the host already provides
SKIP="libc6 libgcc-s1 libstdc++6 libgmp10 libzstd1 zlib1g libmpfr6 libmpc3 libisl23 libjansson4 libsframe1" \
  fetch "$TC/cross" amd64 gcc-12-aarch64-linux-gnu g++-12-aarch64-linux-gnu binutils-aarch64-linux-gnu

# Static qemu-aarch64 for smoke-testing binaries on the build host
SKIP="libc6 libgcc-s1" fetch "$TC/qemu" amd64 qemu-user-static

# --- fix-ups -------------------------------------------------------------------------------------
# 1) absolute symlinks inside the sysroot would dangle on the host -> make them relative
python3 -I - "$TC/sysroot" <<'PY'
import os,sys
root=sys.argv[1]
for d,_,fs in os.walk(root):
    for f in fs:
        p=os.path.join(d,f)
        if os.path.islink(p):
            t=os.readlink(p)
            if t.startswith('/'):
                new=os.path.join(root,t.lstrip('/'))
                if os.path.lexists(new): os.unlink(p); os.symlink(os.path.relpath(new,d),p)
PY
# 2) the cross package ships its own copy of glibc; point the compiler's built-in lib dir at the sysroot instead
#    so the linker never mixes the two (its libc.so linker script uses absolute /usr/... paths)
G="$TC/cross/usr/aarch64-linux-gnu"
[ -L "$G/lib" ] || { mv "$G/lib" "$G/lib.orig"; ln -s ../../../sysroot/usr/lib/aarch64-linux-gnu "$G/lib"; }
echo "toolchain ready in $TC"
echo "compiler libs need: export LD_LIBRARY_PATH=$TC/cross/usr/lib/x86_64-linux-gnu"
