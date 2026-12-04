"""Shared locations for the build and packaging helpers."""
# SPDX-License-Identifier: GPL-2.0-or-later
import os
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
WORK = Path(os.environ.get('VLC_WORK_DIR', str(REPO / '.work'))).resolve()
PINS = dict(line.split('=', 1) for line in (REPO / 'config/versions.env').read_text().splitlines()
            if line and not line.startswith('#'))
TOOLCHAIN = WORK / 'toolchains' / PINS['VLC_TOOLCHAIN_NAME']
