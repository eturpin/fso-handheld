#!/bin/bash
# Builds SDL3 (release 3.4.18 plus the Mali fbdev video driver patches) for the RG40XX H and installs it into the
# cross sysroot under /opt/sdl3-mali, where the FSO build finds it through pkg-config.
#
# The patch is patches/sdl3/*.patch; sdl3-src is a checkout of the release-3.4.18 tag with that patch applied.
set -euo pipefail
W=$(cd "$(dirname "$0")/.." && pwd)
TC=$W/toolchain
SRC=$W/sdl3-src
B=$TC/sdl3-build
PREFIX=/opt/sdl3-mali
export LD_LIBRARY_PATH=$TC/cross/usr/lib/x86_64-linux-gnu

if [ ! -d "$SRC/.git" ]; then
  git clone --branch release-3.4.18 --depth 1 https://github.com/libsdl-org/SDL.git "$SRC"
  git -C "$SRC" am "$W"/patches/sdl3/*.patch
fi

# Console build: no X11/Wayland, no Vulkan, no sound servers (the game uses OpenAL on top of the firmware's PipeWire).
# KMSDRM is built in (it loads libdrm/libgbm at run time, so nothing new is needed on devices without them): devices
# with a DRM device use it, and the Mali fbdev driver is only used where there is none.
cmake -S "$SRC" -B "$B" -G "Unix Makefiles" -DCMAKE_TOOLCHAIN_FILE="$W/toolchain-rg40xxh.cmake" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
  -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF -DSDL_INSTALL_DOCS=OFF \
  -DSDL_UNIX_CONSOLE_BUILD=ON -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_MALIFBDEV=ON -DSDL_KMSDRM=ON -DSDL_KMSDRM_SHARED=ON -DSDL_VULKAN=OFF \
  -DSDL_PIPEWIRE=OFF -DSDL_PULSEAUDIO=OFF -DSDL_JACK=OFF -DSDL_SNDIO=OFF -DSDL_OSS=OFF
cmake --build "$B" -j"$(nproc)"
DESTDIR="$TC/sysroot" cmake --install "$B" --strip
echo "SDL3 installed in $TC/sysroot$PREFIX"
