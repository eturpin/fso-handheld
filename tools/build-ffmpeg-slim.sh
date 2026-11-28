#!/bin/bash
# Builds a small LGPL-only FFmpeg (shared) for the RG40XX H into $TC/sysroot/opt/ffmpeg-slim.
# FFmpeg 6.1.x on purpose: FSO sets the resampler channel layout through the "in_channel_layout" option, which
# FFmpeg 7 removed (cutscene audio then fails with "Error while converting audio").
# Only what FreeSpace Open needs: the retail Interplay MVE cutscenes plus Ogg/Theora/Vorbis, WebM and the
# common audio formats that mods use. No GPL parts, no external libraries, no network.
set -euo pipefail
W=$(cd "$(dirname "$0")/.." && pwd)
TC=$W/toolchain
VER=${FFMPEG_VERSION:-6.1.2}
SRC=$TC/src/ffmpeg-$VER
PREFIX=/opt/ffmpeg-slim   # installed into the sysroot (DESTDIR) so pkg-config's sysroot handling works
export LD_LIBRARY_PATH=$TC/cross/usr/lib/x86_64-linux-gnu

if [ ! -d "$SRC" ]; then
  mkdir -p "$TC/src"
  curl -sSfL -o "$TC/src/ffmpeg-$VER.tar.xz" "https://ffmpeg.org/releases/ffmpeg-$VER.tar.xz"
  tar -C "$TC/src" -xf "$TC/src/ffmpeg-$VER.tar.xz"
fi

B=$TC/ffmpeg-build
rm -rf "$B"; mkdir -p "$B"; cd "$B"
CROSS=$TC/cross/usr/bin/aarch64-linux-gnu-
"$SRC/configure" \
  --prefix="$PREFIX" --enable-cross-compile --arch=aarch64 --target-os=linux \
  --cc="${CROSS}gcc-12" --cxx="${CROSS}g++-12" --ar="${CROSS}ar" --nm="${CROSS}nm" --ranlib="${CROSS}ranlib" --strip="${CROSS}strip" \
  --sysroot="$TC/sysroot" --extra-cflags="-mcpu=cortex-a53" \
  --pkg-config=false \
  --enable-shared --disable-static --enable-pic \
  --disable-programs --disable-doc --disable-debug --disable-network --disable-autodetect \
  --disable-everything --disable-avdevice --disable-avfilter --disable-postproc \
  --enable-swscale --enable-swresample \
  --enable-protocol=file \
  --enable-demuxer=ipmovie,ogg,matroska,mov,avi,mpegps,mp3,flac,wav,aac \
  --enable-decoder=interplay_video,interplay_dpcm,theora,vorbis,vp8,vp9,mpeg1video,mpeg2video,mpeg4,opus,mp3,mp3float,flac,aac,pcm_s16le,pcm_s16be,pcm_u8,adpcm_ima_wav,adpcm_ms,msrle,rawvideo \
  --enable-parser=vorbis,vp8,vp9,mpegvideo,mpeg4video,mpegaudio,flac,opus,aac
make -j"$(nproc)"
make install DESTDIR="$TC/sysroot"
echo "LGPL FFmpeg installed in $TC/sysroot$PREFIX"
