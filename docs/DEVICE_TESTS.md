# Device test record

## Test1 — 2026-12-04

**Result: Surface RT tests passed on both Windows 10 RT Enterprise build 15035 and Windows RT 8.1, as confirmed by the device owner.**

| Device / OS | Result |
| --- | --- |
| Surface RT / Windows 10 RT Enterprise build 15035 | Test passed; owner confirmed |
| Surface RT / Windows RT 8.1 | Test passed; owner confirmed |
| Surface 2 / Tegra 4 | Target; not tested |

| Field | Recorded value |
| --- | --- |
| Device | Surface RT / Tegra 3 |
| Application | VLC 3.0.24 Windows ARM32 test1 with its original Qt desktop UI |
| Evidence | Device owner's report and subsequent confirmation of both operating systems |
| Follow-up evidence | Logs and media-specific results will be added when supplied |

This record reflects the owner's device tests. Surface 2 remains a separate target awaiting a device report.

## Next checks

Start with the supplied sample, then normal 720p and 1080p H.264 8-bit files. Check video, audio, pause, seeking, subtitles and closing/reopening files. Record codec, resolution, frame rate and approximate bitrate. Use `Start-VLC.cmd` to collect `logs/standard/REPORT.txt`; close VLC to finish the report. Compare the software launcher only when useful for isolating a rendering/decoder problem.

If the program cannot start, preserve the Windows dialog text even if no VLC log was produced. Do not replace ARM32 dependencies with x86/x64/ARM64 DLLs. The test scripts read basic OS information and write local reports; they do not modify the system's execution/signing policy.
