#!/bin/bash
# Configure FSO for RG40XX H (GLES 3.x, no Vulkan)
#
# CMAKE_CXX_STANDARD_LIBRARIES=-lz: cross builds use the prebuilt static libfreetype, which needs zlib (ftgzip) but does
# not declare it, and the linker would drop an earlier, "unneeded" libz.so before FreeType asks for it.
W=$(cd "$(dirname "$0")" && pwd)
export LD_LIBRARY_PATH=$W/toolchain/cross/usr/lib/x86_64-linux-gnu
cmake -S $W/src -B $W/build -G "Unix Makefiles" -DCMAKE_TOOLCHAIN_FILE=$W/toolchain-rg40xxh.cmake -DCMAKE_BUILD_TYPE=Release \
 -DFSO_BUILD_WITH_OPENGL_ES=ON -DFSO_BUILD_WITH_VULKAN=OFF -DFSO_BUILD_WITH_FFX=OFF -DFSO_BUILD_WITH_OPENXR=OFF -DFSO_BUILD_WITH_DISCORD=OFF \
 -DFSO_BUILD_FRED2=OFF -DFSO_BUILD_QTFRED=OFF -DFSO_USE_LTO=OFF -DFSO_BUILD_TESTS=OFF -DFSO_RELEASE_LOGGING=ON "-DCMAKE_EXE_LINKER_FLAGS=-static-libstdc++ -static-libgcc" "-DCMAKE_CXX_STANDARD_LIBRARIES=-lz" -DEMBEDFILE_PATH=$W/host-tools/embedfile "$@"
