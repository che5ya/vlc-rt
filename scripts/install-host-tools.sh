#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
mkdir -p "$root/host-bootstrap" "$root/logs"
cp "$VLC_RT_REPO/config/host-linux-64.explicit.txt" "$root/host-bootstrap/host-linux-64.explicit.txt"
mamba="$root/host-bootstrap/micromamba"
mamba_sha=$VLC_MICROMAMBA_SHA256
if ! test -f "$mamba"; then
    curl -fsSL --retry 2 --max-time 120 \
        https://github.com/mamba-org/micromamba-releases/releases/download/2.10.0-0/micromamba-linux-64 \
        -o "$mamba.partial"
    printf '%s  %s\n' "$mamba_sha" "$mamba.partial" | sha256sum -c -
    mv "$mamba.partial" "$mamba"
fi
printf '%s  %s\n' "$mamba_sha" "$mamba" | sha256sum -c -
chmod u+x "$mamba"
export XDG_CACHE_HOME="$root/host-bootstrap/cache"
export CONDA_PKGS_DIRS="$root/host-bootstrap/pkgs"
# Micromamba also registers this prefix in ~/.conda/environments.txt.
# If sandboxed, use the supported approval flow for that user-level write.
action=create
if test -d "$root/host/conda-meta"; then action=install; fi
if python3 - "$root" <<'PY'
import json, sys
from pathlib import Path
root = Path(sys.argv[1])
expected = {line for line in (root/'host-bootstrap/host-linux-64.explicit.txt').read_text().splitlines() if line.startswith('https://')}
actual = set()
for path in (root/'host/conda-meta').glob('*.json'):
    package = json.loads(path.read_text())
    actual.add(package.get('url', '') + '#' + package.get('sha256', ''))
sys.exit(0 if expected and expected <= actual else 1)
PY
then
    printf 'All pinned host package records already match.\n'
else
    "$mamba" --no-rc "$action" -y -r "$root/host-bootstrap/mamba-root" \
        -p "$root/host" --file "$root/host-bootstrap/host-linux-64.explicit.txt"
fi
export PATH="$root/host/bin:$PATH"
autoconf --version | head -1
automake --version | head -1
libtool --version | head -1
cmake --version | head -1
bison --version | head -1
flex --version
