#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
mkdir -p "$root/build/desktop-armv7" "$root/target/lib/pkgconfig"
cd "$root/build/desktop-armv7"
export PATH="$root/build/host-tools/build/bin:$root/host/bin:$root/toolchains/$VLC_TOOLCHAIN_NAME/bin:$PATH"
# Never resolve target dependencies from Linux host pkg-config files.
export PKG_CONFIG_LIBDIR="$root/target/lib/pkgconfig"
export PKG_CONFIG_PATH=
export PKG_CONFIG="$root/host/bin/pkg-config.bin"
export CC=armv7-w64-mingw32-clang
export CXX=armv7-w64-mingw32-clang++
export AR=armv7-w64-mingw32-ar
export RANLIB=armv7-w64-mingw32-ranlib
export CPPFLAGS="-I$root/target/include -D_WIN32_WINNT=0x0602 -DWINVER=0x0602 -DNTDDI_VERSION=0x06020000 -D_UCRT -D__MSVCRT_VERSION__=0xE00"
export CFLAGS='-O2 -g -mcpu=cortex-a9 -mthumb'
export CXXFLAGS='-O2 -g -mcpu=cortex-a9 -mthumb --start-no-unused-arguments -Wl,-l:libunwind.a --end-no-unused-arguments'
# Static LLVM C++/unwind/pthread linkage follows extras/package/win32/build.sh.
# UCRT itself remains a device runtime dependency.
export LDFLAGS="-L$root/target/lib -Wl,--major-subsystem-version,6,--minor-subsystem-version,2 --start-no-unused-arguments -Wl,-l:libunwind.a -Wl,-l:libpthread.a -static-libstdc++ --end-no-unused-arguments"
# Desktop player: actual VLC executable, standard Qt UI and translations.
# This first device package focuses on local media, subtitles and normal controls.
exec "$root/build/vlc-3.0.24-generated/configure" \
    --host=armv7-w64-mingw32 --build=x86_64-pc-linux-gnu --prefix="$root/target" \
    --with-contrib="$root/target" \
    --enable-vlc --enable-qt --disable-skins2 --enable-nls --disable-lua \
    --disable-update-check --disable-dvdread --disable-dvdnav --disable-dvbpsi \
    --disable-chromecast --enable-avcodec --enable-merge-ffmpeg
