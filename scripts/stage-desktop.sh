#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
bash "$VLC_RT_REPO/scripts/build-desktop.sh" install DESTDIR="$root/build/desktop-stage"
printf 'Staged files: %s\n' "$root/build/desktop-stage$root/target"
