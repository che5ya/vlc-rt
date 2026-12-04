#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Read back a player ZIP and validate its manifest and ARM32 PE files."""
import argparse
import hashlib
import json
import struct
import zipfile
from pathlib import PurePosixPath

def check_pe(data, name):
    pe = struct.unpack_from('<I', data, 0x3c)[0]
    assert data[pe:pe+4] == b'PE\0\0', name
    assert struct.unpack_from('<H', data, pe+4)[0] == 0x1c4, name
    opt = pe+24
    assert struct.unpack_from('<H', data, opt)[0] == 0x10b, name
    assert struct.unpack_from('<HH', data, opt+48) == (6, 2), name
    assert struct.unpack_from('<I', data, opt+16)[0] & 1, name

def verify(path):
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None, 'ZIP CRC failure'
        names = z.namelist()
        assert len(set(names)) == len(names), 'Duplicate ZIP entries'
        manifests = [n for n in names if n.count('/') == 1 and n.endswith('/MANIFEST.json')]
        assert len(manifests) == 1, 'Expected one package manifest'
        prefix = manifests[0].rsplit('/', 1)[0]+'/'
        manifest = json.loads(z.read(manifests[0]))
        listed = set()
        pe_files = 0
        for row in manifest['files']:
            rel = PurePosixPath(row['path'])
            assert not rel.is_absolute() and '..' not in rel.parts and '\\' not in str(rel), rel
            assert str(rel) not in listed, rel
            listed.add(str(rel))
            data = z.read(prefix+str(rel))
            assert hashlib.sha256(data).hexdigest() == row['sha256'], rel
            if rel.suffix.lower() in ('.exe', '.dll'):
                check_pe(data, rel)
                pe_files += 1
        assert set(names) == {prefix+x for x in listed} | {manifests[0]}, 'Unlisted ZIP contents'
        required = {'vlc.exe', 'libvlc.dll', 'libvlccore.dll', 'plugins/gui/libqt_plugin.dll',
                    'locale/ko/LC_MESSAGES/vlc.mo', 'samples/sample-360p.mp4',
                    'SOURCE.txt', 'README-START-HERE.txt', 'Start-VLC.cmd', 'Play-Sample.cmd'}
        assert required <= listed, required-listed
        return {'files':len(listed), 'arm32_pe_files':pe_files, 'verified':True}

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive')
    print(json.dumps(verify(parser.parse_args().archive)))
