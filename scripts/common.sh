#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail
VLC_RT_REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "$VLC_RT_REPO/config/versions.env"
export VLC_WORK_DIR=$(realpath -m "${VLC_WORK_DIR:-$VLC_RT_REPO/.work}")
export VLC_JOBS=${VLC_JOBS:-3}
case "$VLC_WORK_DIR" in *[[:space:]]*) printf 'Use a build directory without whitespace.\n' >&2; exit 1;; esac
[[ "$VLC_JOBS" =~ ^[1-9][0-9]*$ ]] || { printf 'VLC_JOBS must be a positive integer.\n' >&2; exit 1; }
root=$VLC_WORK_DIR
mkdir -p "$root/logs"
