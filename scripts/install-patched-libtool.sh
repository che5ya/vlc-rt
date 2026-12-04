#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
export PATH="$root/host/bin:$PATH"
mkdir -p "$root/build/host-tools" "$root/logs"
cd "$root/build/host-tools"
if ! test -x build/bin/libtool; then
    NEEDED=libtool "$root/sources/vlc/extras/tools/bootstrap" > "$root/logs/patched-libtool-bootstrap.log" 2>&1
    make -j"$VLC_JOBS" .libtool > "$root/logs/patched-libtool-build.log" 2>&1
fi
test "$(build/bin/libtool --version | head -n1)" = 'libtool (GNU libtool) 2.6.2'
build/bin/libtool --version | head -n1
