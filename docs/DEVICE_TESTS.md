# Device test record

## Test1 — 2026-12-04

**Result: initial execution test passed, according to the device owner's report. No errors were observed.**

| Field | Recorded value |
| --- | --- |
| Device | Surface RT / Tegra 3 |
| OS | Previously confirmed Windows 10 RT Enterprise build 15035; no later OS change reported |
| Application | VLC 3.0.24 Windows ARM32 test1 with its original Qt desktop UI |
| Evidence | User's report in the development conversation |
| Other videos | Not tested because of limited time |
| Exact launcher, media and duration | Not supplied |
| Logs / performance counters | Not supplied |
| Hardware decoding | Not established |

Do not infer that the included sample, every codec, subtitle rendering, 720p/1080p performance or long-duration playback has been validated. RT 8.1, RT 8.0 and Surface 2 remain targets without device results.

## Next checks

Start with the supplied sample, then normal 720p and 1080p H.264 8-bit files. Check video, audio, pause, seeking, subtitles and closing/reopening files. Record codec, resolution, frame rate and approximate bitrate. Use `Start-VLC.cmd` to collect `logs/standard/REPORT.txt`; close VLC to finish the report. Compare the software launcher only when useful for isolating a rendering/decoder problem.

If the program cannot start, preserve the Windows dialog text even if no VLC log was produced. Do not replace ARM32 dependencies with x86/x64/ARM64 DLLs. The test scripts read basic OS information and write local reports; they do not modify the system's execution/signing policy.
