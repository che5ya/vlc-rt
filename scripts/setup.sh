#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
mkdir -p "$root/sources" "$root/toolchains"
if ! test -e "$root/sources/vlc"; then
    git clone --depth 1 --branch "$VLC_VERSION" --single-branch \
        https://github.com/videolan/vlc.git "$root/sources/vlc"
fi
if test -d "$root/sources/vlc/.git"; then
    test "$(git -C "$root/sources/vlc" rev-parse HEAD)" = "$VLC_SOURCE_COMMIT"
else
    # A corresponding-source release contains the exported source plus this pin.
    test "$(cat "$root/sources/vlc/.source-commit")" = "$VLC_SOURCE_COMMIT"
fi
archive="$root/toolchains/$VLC_TOOLCHAIN_NAME.tar.xz"
if ! test -f "$archive"; then
    curl -fL --retry 2 --max-time 300 \
        "https://github.com/mstorsjo/llvm-mingw/releases/download/20261202/$VLC_TOOLCHAIN_NAME.tar.xz" \
        -o "$archive.partial"
    printf '%s  %s\n' "$VLC_TOOLCHAIN_SHA256" "$archive.partial" | sha256sum -c -
    mv "$archive.partial" "$archive"
fi
printf '%s  %s\n' "$VLC_TOOLCHAIN_SHA256" "$archive" | sha256sum -c -
if ! test -d "$root/toolchains/$VLC_TOOLCHAIN_NAME"; then
    tar -xf "$archive" -C "$root/toolchains"
fi
bash "$VLC_RT_REPO/scripts/install-host-tools.sh"
bash "$VLC_RT_REPO/scripts/install-patched-libtool.sh"
bash "$VLC_RT_REPO/scripts/prepare-vlc-source.sh"
bash "$VLC_RT_REPO/scripts/build-probes.sh"
bash "$VLC_RT_REPO/scripts/prepare-contrib.sh"
bash "$VLC_RT_REPO/scripts/build-contrib.sh"
printf 'ARM32 desktop dependencies prepared. See docs/BUILD.md for the player build.\n'
