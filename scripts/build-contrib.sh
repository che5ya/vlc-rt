#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
export PATH="$root/build/host-tools/build/bin:$root/host/bin:$root/toolchains/$VLC_TOOLCHAIN_NAME/bin:$PATH"
export PKG_CONFIG_PATH=
export PKG_CONFIG_LIBDIR="$root/target/lib/pkgconfig"
export PKG_CONFIG="$root/host/bin/pkg-config.bin"
cd "$root/build/contrib-armv7"
exec make -j"$VLC_JOBS" \
    TARBALLS="$root/downloads" VLC_TOOLS="$root/build/host-tools/build" \
    VIDEOLAN=https://downloads.videolan.org/pub/videolan \
    CONTRIB_VIDEOLAN=https://downloads.videolan.org/pub/contrib \
    MINGW64_URL=https://downloads.videolan.org/pub/contrib/mingw64/mingw-w64-v14.0.0.tar.bz2 \
    GNU=https://ftpmirror.gnu.org/gnu "$@"
