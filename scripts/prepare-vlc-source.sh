#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
src="$root/sources/vlc"
export_dir="$root/build/vlc-$VLC_VERSION-generated"
if test -d "$src/.git"; then
    test "$(git -C "$src" rev-parse HEAD)" = "$VLC_SOURCE_COMMIT"
    revision=$(git -C "$src" describe --tags --long --match '?.*.*' --always)
else
    test "$(cat "$src/.source-commit")" = "$VLC_SOURCE_COMMIT"
    revision=$(cat "$src/.source-revision")
fi
if ! test -e "$export_dir"; then
    mkdir -p "$export_dir"
    if test -d "$src/.git"; then
        git -C "$src" archive HEAD | tar -xf - -C "$export_dir"
    else
        cp -a "$src/." "$export_dir/"
    fi
    printf '%s\n' "$VLC_SOURCE_COMMIT" > "$export_dir/.source-commit"
fi
test "$(cat "$export_dir/.source-commit")" = "$VLC_SOURCE_COMMIT"
if ! test -s "$export_dir/src/revision.txt"; then
    printf '%s\n' "$revision" > "$export_dir/src/revision.txt"
fi
export PATH="$root/build/host-tools/build/bin:$root/host/bin:$PATH"
export VLC_TOOLS="$root/build/host-tools/build"
if ! test -f "$export_dir/configure" || ! test -f "$export_dir/.bootstrapped-vlc-libtool-2.6.2"; then
    (cd "$export_dir" && ./bootstrap) > "$root/logs/vlc-bootstrap.log" 2>&1
    touch "$export_dir/.bootstrapped-vlc-libtool-2.6.2"
fi
"$export_dir/configure" --version
