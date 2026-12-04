#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Build a complete target-source bundle alongside a player release."""
import argparse
import hashlib
import json
import shutil
import subprocess
import tarfile
from pathlib import Path
from buildenv import REPO, WORK, PINS

def export_git(source, revision, destination):
    destination.mkdir(parents=True)
    process = subprocess.Popen(['git','-C',str(source),'archive',revision],stdout=subprocess.PIPE)
    # Inputs are the verified Git revisions maintained by this recipe.
    with tarfile.open(fileobj=process.stdout, mode='r|') as archive:
        archive.extractall(destination, filter='data')
    assert process.wait() == 0

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--name',default='VLC-3.0.24-Windows-ARM32-test1')
    parser.add_argument('--output',type=Path,default=REPO/'dist')
    args=parser.parse_args()
    if Path(args.name).name != args.name or args.name in ('.','..'):
        parser.error('Invalid bundle name')
    output=args.output/(args.name+'-sources')
    archive=args.output/(args.name+'-sources.tar.gz')
    if output.exists() or archive.exists(): parser.error('Source output already exists')
    assert not subprocess.check_output(['git','-C',str(REPO),'status','--porcelain']).strip(), 'Commit the reviewed recipe first'
    recipe_commit=subprocess.check_output(['git','-C',str(REPO),'rev-parse','HEAD'],text=True).strip()
    export_git(REPO,recipe_commit,output/'recipe')
    export_git(WORK/'sources/vlc',PINS['VLC_SOURCE_COMMIT'],output/'work/sources/vlc')
    (output/'work/sources/vlc/.source-commit').write_text(PINS['VLC_SOURCE_COMMIT']+'\n')
    revision=subprocess.check_output(['git','-C',str(WORK/'sources/vlc'),'describe','--tags','--long','--match','?.*.*','--always'],text=True)
    (output/'work/sources/vlc/.source-revision').write_text(revision)
    downloads=output/'work/downloads'; downloads.mkdir(parents=True)
    for item in json.loads((REPO/'config/contrib-sources.json').read_text()):
        source=WORK/'downloads'/item['file']
        assert hashlib.sha512(source.read_bytes()).hexdigest()==item['sha512'], source
        shutil.copy2(source, downloads/source.name)
    host=output/'work/build/host-tools'; host.mkdir(parents=True)
    for name in ('libtool-2.6.2.tar.gz','help2man-1.47.6.tar.xz'):
        source=WORK/'build/host-tools'/name
        checksum_file=WORK/'sources/vlc/extras/tools/SHA512SUMS'
        expected=next(line.split()[0] for line in checksum_file.read_text().splitlines() if line.split() and line.split()[-1]==name)
        assert hashlib.sha512(source.read_bytes()).hexdigest()==expected, source
        shutil.copy2(source,host/name)
    runtime=output/'runtime-sources'; runtime.mkdir()
    pins=json.loads((REPO/'config/runtime-sources.json').read_text())
    for key, directory in [('llvm_mingw','llvm-mingw-release'),('mingw_w64','mingw-w64-toolchain')]:
        export_git(WORK/'sources'/directory,pins[key]['commit'],runtime/directory)
    llvm=WORK/'runtime-sources'/pins['llvm']['file']
    assert hashlib.sha256(llvm.read_bytes()).hexdigest()==pins['llvm']['sha256']
    shutil.copy2(llvm,runtime/llvm.name)
    shutil.copytree(WORK/'device-samples',output/'work/device-samples')
    (output/'README.txt').write_text('Corresponding source for '+args.name+'\nRecipe commit: '+recipe_commit+'\n\nSee recipe/docs/BUILD.md for setup, application rebuilding and Qt relinking.\nTarget dependency archives and their checksums are included. Host tools and the compiler binary may still need downloading.\n')
    sums=[]
    for path in sorted(output.rglob('*')):
        if path.is_file() and not path.is_symlink():
            sums.append(hashlib.sha256(path.read_bytes()).hexdigest()+'  '+path.relative_to(output).as_posix())
    (output/'SOURCE-SHA256SUMS').write_text('\n'.join(sums)+'\n')
    with tarfile.open(archive,'w:gz',compresslevel=2) as tar:
        tar.add(output,arcname=output.name)
    # Read back every archived regular file against the generated source manifest.
    expected=dict(line.split('  ',1)[::-1] for line in sums)
    seen=set()
    with tarfile.open(archive,'r:gz') as tar:
        for member in tar:
            if member.isfile():
                rel=Path(member.name).relative_to(output.name).as_posix()
                if rel=='SOURCE-SHA256SUMS': continue
                assert hashlib.sha256(tar.extractfile(member).read()).hexdigest()==expected[rel], rel
                seen.add(rel)
    assert seen==set(expected)
    print(json.dumps({'archive':str(archive),'bytes':archive.stat().st_size,'recipe_commit':recipe_commit,
                      'sha256':hashlib.sha256(archive.read_bytes()).hexdigest(),'verified_files':len(seen)},indent=2))

if __name__=='__main__': main()
