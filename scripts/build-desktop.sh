#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
export PATH="$root/build/host-tools/build/bin:$root/host/bin:$root/toolchains/$VLC_TOOLCHAIN_NAME/bin:$PATH"
export PKG_CONFIG_PATH=
export PKG_CONFIG_LIBDIR="$root/target/lib/pkgconfig"
export PKG_CONFIG="$root/host/bin/pkg-config.bin"
cd "$root/build/desktop-armv7"
exec make -j"$VLC_JOBS" "$@"
