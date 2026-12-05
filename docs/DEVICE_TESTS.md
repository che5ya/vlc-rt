# Device test record

## Test1 — current status as of 2026-12-05

**Windows 10 RT Enterprise build 15035: test passed. Windows RT 8.1: startup blocked by missing UCRT; retest pending after system updates.**

| Device / OS | Result |
| --- | --- |
| Surface RT / Windows 10 RT Enterprise build 15035 | Test passed; owner confirmed |
| Surface RT / Windows RT 8.1 | Missing UCRT DLL during startup; system updates incomplete; retest pending |
| Surface 2 / Tegra 4 | Target; not tested |

| Field | Recorded value |
| --- | --- |
| Device | Surface RT / Tegra 3 |
| Application | VLC 3.0.24 Windows ARM32 test1 with its original Qt desktop UI |
| Evidence | Device owner's latest report: Windows 10 works; RT 8.1 reports a missing UCRT DLL after downgrade |
| Follow-up evidence | Logs and media-specific results will be added when supplied |

This record reflects the owner's device tests. Surface 2 remains a separate target awaiting a device report.

## RT 8.1 startup report — 2026-12-05

After downgrading to Windows RT 8.1, the owner reported that VLC could not start because `api-ms-win-crt-stdio-l1-1-0.dll` was missing. Windows updates and patches had not finished installing. This report supersedes the earlier December 4 entry that listed RT 8.1 as passed.

The packaged executable and core/Qt DLLs import UCRT API sets, including this DLL. The package does not bundle Microsoft's UCRT. Complete the applicable Windows RT 8.1 updates and restart before retesting the same player. A compatible ARM32 UCRT installation should address this missing-runtime prerequisite; successful VLC startup and playback still need a fresh device result. x86, x64 and ARM64 runtime packages do not match this ARM32 build.

If the error persists after updates, record the exact DLL or entry-point message and the installed update state. Do not obtain individual DLLs from third-party download sites or copy Windows 10 system DLLs into the RT 8.1 system directory.

## Next checks

Start with the supplied sample, then normal 720p and 1080p H.264 8-bit files. Check video, audio, pause, seeking, subtitles and closing/reopening files. Record codec, resolution, frame rate and approximate bitrate. Use `Start-VLC.cmd` to collect `logs/standard/REPORT.txt`; close VLC to finish the report. Compare the software launcher only when useful for isolating a rendering/decoder problem.

If the program cannot start, preserve the Windows dialog text even if no VLC log was produced. Do not replace ARM32 dependencies with x86/x64/ARM64 DLLs. The test scripts read basic OS information and write local reports; they do not modify the system's execution/signing policy.
