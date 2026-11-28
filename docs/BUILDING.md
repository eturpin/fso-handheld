# Building the port

Everything is built on an x86-64 Linux PC without root. Only Python 3, curl, git, cmake, make and a few other standard
tools are needed on the host; the cross compiler and the arm64 sysroot are assembled from Debian packages.

```
tools/setup-toolchain.sh        # cross GCC 12, an arm64 sysroot (Debian bookworm), qemu-user    -> toolchain/
tools/build-sdl3.sh             # SDL3 3.4.18 + patches/sdl3 (Mali fbdev driver)                 -> toolchain/sysroot/opt/sdl3-mali
tools/build-ffmpeg-slim.sh      # small LGPL FFmpeg 6.1.x                                        -> toolchain/sysroot/opt/ffmpeg-slim
# FSO itself, into src/ (with submodules): either the branch that already has the changes,
git clone --recursive -b gles-handheld https://github.com/eturpin/fs2open.github.com src
# or upstream FSO (2026-11-20 or newer) plus the patch series:
#   git clone --recursive https://github.com/scp-fs2open/fs2open.github.com src && git -C src am ../patches/series/*.patch
mkdir -p host-tools && g++ -O2 -std=c++17 -o host-tools/embedfile src/tools/embedfile/embedfile.cpp   # host helper
./configure.sh && cmake --build build -j"$(nproc)"
tools/package.sh                # dist/freespaceopen.zip
```

## Notes

* **SDL3** is built as a console build (no X11/Wayland) with SDL's KMSDRM driver and the `mali` fbdev video driver (the launcher picks one: `mali` only where there is no `/dev/dri`). FSO finds it through pkg-config.
* **FFmpeg** is deliberately 6.1.x: FSO sets the audio resampler's channel layout through an option FFmpeg 7 removed, which
  makes cutscene audio fail ("Error while converting audio"). It is an LGPL build of only what the retail cutscenes and
  common mod formats need (about 5 MB instead of a 160 MB set of GPL libraries).
* **FSO** is configured for OpenGL ES (`FSO_BUILD_WITH_OPENGL_ES=ON`), no Vulkan, no OpenXR; see `configure.sh` for the
  flags and why `-lz` is added.
* The binary needs glibc >= 2.35 and the system's libstdc++ (6.0.30+), OpenAL and libpng.
* Measurement helpers used while tuning (not part of the package): `tools/pcprof` (sampling profiler for devices without
  `perf`) and `tools/glcount` (counts GL calls per frame through SDL_GL_GetProcAddress).

## The patches

`patches/series/` (FSO) and `patches/sdl3/` (SDL3) are plain `git format-patch` output. The FSO series is also available,
squashed into 3 commits by topic, as the branch `gles-handheld` of https://github.com/eturpin/fs2open.github.com.
`docs/upstream-issues.md` has notes on the problems found in FSO while porting.
