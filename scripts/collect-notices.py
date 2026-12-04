#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Collect source-distribution notices, preserving relative provenance."""
import argparse
import shutil
from pathlib import Path
from buildenv import REPO, WORK, TOOLCHAIN

COMPONENTS = ('ffmpeg', 'qt', 'qtsvg', 'gettext', 'libass', 'ebml', 'matroska',
              'iconv', 'fontconfig', 'freetype', 'fribidi', 'harfbuzz', 'gsm',
              'libxml2', 'openjpeg', 'png', 'utfcpp', 'mingw64', 'zlib')

def collect(destination):
    destination = Path(destination)
    result = {}
    sources = {'VLC': WORK/'sources/vlc'}
    sources.update({x: WORK/'build/contrib-armv7'/x for x in COMPONENTS})
    for component, source in sources.items():
        if not source.is_dir():
            raise ValueError(f'Missing source tree for notice collection: {source}')
        count = 0
        for path in source.rglob('*'):
            if not path.is_file() or path.is_symlink():
                continue
            if any(x in ('.git', 'vlc_build', 'build', '.libs', '.deps') for x in path.relative_to(source).parts):
                continue
            name = path.name.upper()
            if not (name.startswith(('LICENSE', 'LICENCE', 'COPYING', 'NOTICE', 'COPYRIGHT', 'LGPL_EXCEPTION')) or name in ('AUTHORS', 'AUTHORS.TXT', 'FTL.TXT', 'GPLV2.TXT')):
                continue
            data = path.read_bytes()
            if b'\0' in data:
                continue
            dest = destination/component/path.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(path, dest)
            count += 1
        if not count:
            raise ValueError(f'No notices found for {component}')
        result[component] = count
    dest = destination/'LLVM-MinGW'
    dest.mkdir(parents=True, exist_ok=True)
    shutil.copy2(TOOLCHAIN/'LICENSE.TXT', dest/'LICENSE.TXT')
    result['LLVM-MinGW'] = 1
    shutil.copytree(REPO/'licenses/MinGW-w64', destination/'MinGW-w64-toolchain')
    result['MinGW-w64-toolchain'] = sum(p.is_file() for p in (destination/'MinGW-w64-toolchain').rglob('*'))
    return result

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('destination', type=Path)
    args = parser.parse_args()
    print(collect(args.destination))
