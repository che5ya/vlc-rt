#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Fetch pinned toolchain/runtime source inputs for a corresponding-source release."""
import hashlib
import json
import subprocess
from buildenv import REPO, WORK

pins = json.loads((REPO/'config/runtime-sources.json').read_text())
for key, directory in [('llvm_mingw', 'llvm-mingw-release'), ('mingw_w64', 'mingw-w64-toolchain')]:
    pin = pins[key]
    path = WORK/'sources'/directory
    if not path.exists():
        path.mkdir(parents=True)
        subprocess.run(['git','init','-q',str(path)],check=True)
        subprocess.run(['git','-C',str(path),'remote','add','origin',pin['repository']],check=True)
        subprocess.run(['git','-C',str(path),'fetch','--depth','1','origin',pin['commit']],check=True)
        subprocess.run(['git','-C',str(path),'checkout','--detach','FETCH_HEAD'],check=True)
    actual = subprocess.check_output(['git','-C',str(path),'rev-parse','HEAD'],text=True).strip()
    assert actual == pin['commit'], (path,actual)
pin = pins['llvm']
path = WORK/'runtime-sources'/pin['file']
path.parent.mkdir(parents=True,exist_ok=True)
if not path.exists():
    partial = path.with_suffix(path.suffix+'.partial')
    subprocess.run(['curl','-fL','--retry','2','--max-time','600',pin['url'],'-o',str(partial)],check=True)
    assert hashlib.sha256(partial.read_bytes()).hexdigest() == pin['sha256'], partial
    partial.rename(path)
assert hashlib.sha256(path.read_bytes()).hexdigest() == pin['sha256'], path
print('Pinned runtime sources verified.')
