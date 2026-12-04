#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
export PATH="$root/build/host-tools/build/bin:$root/host/bin:$root/toolchains/$VLC_TOOLCHAIN_NAME/bin:$PATH"
export PKG_CONFIG="$root/host/bin/pkg-config.bin"
export PKG_CONFIG_PATH=
export PKG_CONFIG_LIBDIR="$root/target/lib/pkgconfig"
mkdir -p "$root/build/contrib-armv7" "$root/downloads" "$root/target"
cd "$root/build/contrib-armv7"
"$root/build/vlc-3.0.24-generated/contrib/bootstrap" \
    --build=x86_64-pc-linux-gnu --host=armv7-w64-mingw32 --prefix="$root/target" \
    --disable-all --disable-sout --disable-disc --enable-ffmpeg --enable-ass \
    --enable-matroska --enable-iconv --enable-qt --enable-qtsvg --enable-gettext
cat > config.mak <<'EOF'
CC := armv7-w64-mingw32-clang
CXX := armv7-w64-mingw32-clang++
AR := armv7-w64-mingw32-ar
RANLIB := armv7-w64-mingw32-ranlib
NM := armv7-w64-mingw32-nm
STRIP := armv7-w64-mingw32-strip
WIDL := armv7-w64-mingw32-widl
WINDRES := armv7-w64-mingw32-windres
CPPFLAGS := -D_WIN32_WINNT=0x0602 -DWINVER=0x0602 -DNTDDI_VERSION=0x06020000 -D_UCRT -D__MSVCRT_VERSION__=0xE00
CFLAGS := $(CPPFLAGS) -O2 -g -mcpu=cortex-a9 -mthumb
CXXFLAGS := $(CFLAGS)
LDFLAGS := -Wl,--major-subsystem-version,6,--minor-subsystem-version,2
# Conda's pkg-config shell wrapper appends Linux host paths even with LIBDIR.
# Use its pinned underlying binary, which honors the target-only LIBDIR.
EOF
printf 'PKG_CONFIG := %s\nPKG_CONFIG_LIBDIR := %s\n' "$root/host/bin/pkg-config.bin" "$root/target/lib/pkgconfig" >> config.mak
