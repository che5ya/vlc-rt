# Device test record

## Test1 — current status as of 2026-12-05

The device owner reported that VLC test1 launched and worked normally on both operating systems listed below after meeting their runtime requirements.

| Device / OS | Result |
| --- | --- |
| Surface RT / Windows 10 RT Enterprise build 15035 | Test passed; owner confirmed |
| Surface RT / Windows RT 8.1 | Test passed after installing KB2999226 |
| Surface 2 / Tegra 4 | Target; not tested |

The report covers VLC 3.0.24 Windows ARM32 test1 with the original Qt desktop interface on a Surface RT (Tegra 3). Media-specific results and logs were not supplied.

## RT 8.1 UCRT update

After downgrading to Windows RT 8.1, the owner initially reported that VLC could not start because `api-ms-win-crt-stdio-l1-1-0.dll` was missing. The owner installed the Universal C Runtime update **KB2999226**, then confirmed that VLC launched and worked normally.

For the same error, make sure the prerequisite Windows RT 8.1 update **KB2919355** is installed. Open Microsoft's `WindowsUCRT.zip`, run `Windows8.1-KB2999226-arm.msu` on the Surface RT, and restart before launching VLC again. [Microsoft download and installation instructions](https://www.microsoft.com/en-us/download/details.aspx?id=48234)

## Next checks

Start with the supplied sample, then normal 720p and 1080p H.264 8-bit files. Check video, audio, pause, seeking, subtitles and closing/reopening files. Record codec, resolution, frame rate and approximate bitrate. Use `Start-VLC.cmd` to collect `logs/standard/REPORT.txt` and close VLC to finish the report. Compare the software launcher only when useful for isolating a rendering/decoder problem.

If the program cannot start, preserve the Windows dialog text even if no VLC log was produced. Do not replace ARM32 dependencies with x86/x64/ARM64 DLLs. The test scripts read basic OS information and write local reports; they do not modify the system's execution/signing policy.
