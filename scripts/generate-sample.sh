#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
mkdir -p "$root/device-samples"
"${VLC_SAMPLE_FFMPEG:-/usr/bin/ffmpeg}" -nostdin -hide_banner -loglevel error \
    -f lavfi -i testsrc2=size=640x360:rate=30 \
    -f lavfi -i sine=frequency=440:sample_rate=48000 -t 8 \
    -c:v libx264 -preset veryfast -profile:v baseline -level:v 3.0 \
    -pix_fmt yuv420p -b:v 800k -maxrate 1M -bufsize 2M \
    -c:a aac -b:a 96k -ac 2 -af volume=0.15 -movflags +faststart \
    "$root/device-samples/sample-360p.mp4"
python3 - "$root" <<'PY'
import sys
from pathlib import Path
text = '1\n00:00:00,500 --> 00:00:03,500\nVLC ARM32 — 한글 자막 시험\n\n2\n00:00:04,000 --> 00:00:07,500\n화면·소리·자막이 정상인지 확인해 주세요.\n'
(Path(sys.argv[1])/'device-samples/sample-360p.srt').write_text(text, encoding='utf-8-sig')
PY
