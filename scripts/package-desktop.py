#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Package a staged build or republish the exact device-tested PE files."""
import argparse
import hashlib
import importlib.util
import json
import re
import shutil
import subprocess
import zipfile
from pathlib import Path, PurePosixPath
from buildenv import REPO, WORK, TOOLCHAIN

def module(filename):
    spec = importlib.util.spec_from_file_location(filename.replace('-', '_'), REPO/'scripts'/filename)
    obj = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(obj)
    return obj

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--name', default='VLC-3.0.24-Windows-ARM32-dev')
    parser.add_argument('--output', type=Path, default=REPO/'dist')
    parser.add_argument('--tested-archive', type=Path)
    parser.add_argument('--tag', default='')
    args = parser.parse_args()
    if not re.fullmatch(r'[A-Za-z0-9._-]+', args.name):
        parser.error('Use a simple package name, without paths.')
    out = args.output/args.name
    archive = args.output/(args.name+'.zip')
    if out.exists() or archive.exists():
        parser.error(f'Output already exists: {out}')
    out.mkdir(parents=True)
    baseline = json.loads((REPO/'release/test1-baseline.json').read_text())
    if args.tested_archive:
        assert hashlib.sha256(args.tested_archive.read_bytes()).hexdigest() == baseline['original_archive_sha256'], 'Unrecognized tested archive'
        with zipfile.ZipFile(args.tested_archive) as z:
            assert z.testzip() is None
            name = next(n for n in z.namelist() if n.count('/') == 1 and n.endswith('/MANIFEST.json'))
            prefix = name.rsplit('/',1)[0]+'/'
            old = json.loads(z.read(name))
            for row in old['files']:
                rel = PurePosixPath(row['path'])
                assert not rel.is_absolute() and '..' not in rel.parts and '\\' not in str(rel), rel
                data = z.read(prefix+str(rel))
                assert hashlib.sha256(data).hexdigest() == row['sha256'], rel
                if str(rel).endswith('.ko.txt') or rel.parts[0] == 'licenses':
                    continue
                dest = out/str(rel)
                dest.parent.mkdir(parents=True, exist_ok=True)
                dest.write_bytes(data)
    else:
        stage = WORK/'build/desktop-stage'/str(WORK/'target').lstrip('/')
        for rel in ('bin/vlc.exe', 'bin/libvlc.dll', 'bin/libvlccore.dll', 'lib/vlc/vlc-cache-gen.exe'):
            shutil.copy2(stage/rel, out/Path(rel).name)
        for path in (stage/'lib/vlc/plugins').rglob('*.dll'):
            dest = out/'plugins'/path.relative_to(stage/'lib/vlc/plugins')
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(path, dest)
        shutil.copytree(stage/'share/locale', out/'locale')
        shutil.copytree(WORK/'sources/vlc/share/hrtfs', out/'hrtfs')
        shutil.copytree(WORK/'device-samples', out/'samples')
        shutil.copy2(WORK/'sources/vlc/share/icons/vlc.ico', out/'vlc.ico')
        for name in ('COPYING', 'README', 'NEWS', 'AUTHORS', 'THANKS'):
            shutil.copy2(WORK/'sources/vlc'/name, out/(name+'.txt'))
    for path in (REPO/'packaging').glob('*.cmd'):
        shutil.copy2(path, out/path.name)
    shutil.copy2(REPO/'release/USER_GUIDE.txt', out/'README-START-HERE.txt')
    source_url = 'https://github.com/che5ya/vlc-rt/releases'
    if args.tag:
        source_url += '/tag/'+args.tag
    (out/'SOURCE.txt').write_text('Corresponding source and build/relink instructions:\n'+source_url+'\n\nDownload the matching *-sources.tar.gz asset, not only GitHub\'s automatically generated source ZIP.\nSee licenses/LICENSING.md and the notices in licenses/third-party/.\n')
    notices = module('collect-notices.py').collect(out/'licenses/third-party')
    shutil.copy2(REPO/'docs/LICENSING.md', out/'licenses/LICENSING.md')
    manifest = {'build':args.name, 'source_commit':baseline['source_commit'],
                'device_result':baseline['result'] if args.tested_archive else 'Not device tested',
                'device_result_scope':baseline['limitations'] if args.tested_archive else 'New build',
                'tested_pe_preserved':bool(args.tested_archive), 'notice_files':notices, 'files':[]}
    actual_pe = {}
    for path in sorted(out.rglob('*')):
        if not path.is_file():
            continue
        rel = path.relative_to(out).as_posix()
        row = {'path':rel}
        if path.suffix.lower() in ('.exe', '.dll'):
            if not args.tested_archive:
                subprocess.run([str(TOOLCHAIN/'bin/llvm-strip'), '--strip-debug', str(path)], check=True)
            module('verify-package.py').check_pe(path.read_bytes(), rel)
            data = subprocess.check_output([str(TOOLCHAIN/'bin/llvm-readobj'), '--coff-imports', str(path)], text=True)
            row.update(machine='ARMNT', subsystem_version='6.2', imports=sorted(set(re.findall(r'^\s*Name: (.+)$', data, re.M))))
            actual_pe[rel] = hashlib.sha256(path.read_bytes()).hexdigest()
        row['sha256'] = hashlib.sha256(path.read_bytes()).hexdigest()
        row['size'] = path.stat().st_size
        manifest['files'].append(row)
    if args.tested_archive:
        assert actual_pe == baseline['pe_sha256'], 'PE set differs from tested baseline'
        manifest['original_tested_archive_sha256'] = baseline['original_archive_sha256']
    (out/'MANIFEST.json').write_text(json.dumps(manifest, indent=2)+'\n')
    with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for path in sorted(out.rglob('*')):
            if path.is_file():
                z.write(path, args.name+'/'+path.relative_to(out).as_posix())
    result = module('verify-package.py').verify(archive)
    result.update(archive=str(archive), bytes=archive.stat().st_size,
                  sha256=hashlib.sha256(archive.read_bytes()).hexdigest(), tested_pe_preserved=bool(args.tested_archive))
    print(json.dumps(result, indent=2))

if __name__ == '__main__':
    main()
