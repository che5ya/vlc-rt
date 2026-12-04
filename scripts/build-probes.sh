#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
cd "$root"
toolchain=$root/toolchains/$VLC_TOOLCHAIN_NAME
out=$PWD/build/probes
mkdir -p "$out" logs
common=(-O1 -g -mcpu=cortex-a9 -mthumb -D_WIN32_WINNT=0x0602 -DWINVER=0x0602 -DNTDDI_VERSION=0x06020000 -Wall -Wextra -Werror)
link=(-Wl,--major-subsystem-version,6,--minor-subsystem-version,2)
"$toolchain/bin/armv7-w64-mingw32-clang" "${common[@]}" "${link[@]}" -shared "$VLC_RT_REPO/probes/plugin.c" -o "$out/probe-plugin.dll"
"$toolchain/bin/armv7-w64-mingw32-clang" "${common[@]}" "${link[@]}" "$VLC_RT_REPO/probes/host.c" -luser32 -o "$out/probe-host.exe"
"$toolchain/bin/armv7-w64-mingw32-clang++" "${common[@]}" "${link[@]}" -std=c++17 -static "$VLC_RT_REPO/probes/cxx.cpp" -o "$out/probe-cxx.exe"
"$toolchain/bin/armv7-w64-mingw32-clang" --version > logs/probe-compiler.txt
for file in "$out"/*.exe "$out"/*.dll; do
    name=$(basename "$file")
    "$toolchain/bin/llvm-readobj" --file-headers --coff-imports --coff-exports "$file" > "logs/$name.pe.txt"
    "$toolchain/bin/llvm-objdump" -d "$file" > "logs/$name.disassembly.txt"
done
sha256sum "$out"/*.exe "$out"/*.dll > logs/probe-sha256.txt
python3 - <<'PY'
from pathlib import Path
import struct
for path in sorted(Path('build/probes').glob('*')):
    if path.suffix not in ('.exe', '.dll'): continue
    data = path.read_bytes()
    offset = struct.unpack_from('<I', data, 0x3c)[0]
    assert data[offset:offset+4] == b'PE\0\0', path
    assert struct.unpack_from('<H', data, offset+4)[0] == 0x1c4, path
    opt = offset+24
    assert struct.unpack_from('<H', data, opt)[0] == 0x10b, path
    assert struct.unpack_from('<HH', data, opt+48) == (6, 2), path
    assert struct.unpack_from('<I', data, opt+16)[0] & 1, path
    print(f'PASS static PE check: {path.name}: ARMNT 0x1c4, PE32, subsystem 6.2, Thumb entry')
print('Runtime checks NOT EXECUTED: Windows ARM32 hardware is required.')
PY
