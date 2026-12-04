# VLC for Windows ARM32

An unofficial VLC 3.0.24 desktop build for Surface RT and Surface 2, with the original Qt interface. This repository maintains the build recipe, pinned dependencies, packaging and device-test records. It is independent of VideoLAN and is not an official VLC release.

**Surface RT initial execution test: passed, according to the user's report.** The user reported that test1 ran without errors on the previously identified Surface RT running Windows 10 RT Enterprise build 15035. Other videos were not tested because of limited time. This is not a claim of comprehensive playback, performance or long-duration stability testing.

## Download and try

Get the player ZIP from [the test1 pre-release](https://github.com/che5ya/vlc-rt/releases/tag/v3.0.24-arm32-test1). Extract the entire ZIP into a writable folder on the ARM32 device.

- `Play-Sample.cmd` opens the included eight-second H.264/AAC test clip with Korean SRT subtitles.
- `Start-VLC.cmd` opens VLC so you can choose your own media and records diagnostic logs.
- `vlc.exe` can also be opened directly for ordinary use.
- For a black screen or decoding problem, compare `Play-Sample-Software.cmd`, which forces software decoding and GDI output. This can be slower.

After closing VLC, attach `logs/standard/REPORT.txt` to an issue with the symptoms and media details. If startup fails before a log is created, include the exact Windows error message. See [device testing](docs/DEVICE_TESTS.md).

The binaries are unsigned development builds and depend on the device's ARM32 UCRT and Windows APIs. This package does not install a runtime or change boot/security settings. Windows RT 8.1 and Windows 10 ARM32 build 15035 are required project targets; RT 8.0 remains a target too. Compatibility is only claimed to the extent supported by the table below.

| Device / OS | Current evidence |
| --- | --- |
| Surface RT / Windows 10 RT Enterprise 15035 | User-reported initial execution success; no observed errors |
| Surface RT / Windows RT 8.1 | Target; not tested |
| Windows RT 8.0 | Target; not tested |
| Surface 2 / Tegra 4 | Target; not tested |
| Hardware decoding and sustained playback | Not established by the initial execution report |

## Build

Use Linux x86_64. The original build ran on Debian 13 with five CPUs; the scripts default to three build jobs. Follow [the build instructions](docs/BUILD.md):

```sh
bash scripts/setup.sh
bash scripts/configure-desktop.sh
bash scripts/build-desktop.sh
bash scripts/stage-desktop.sh
bash scripts/generate-sample.sh
python3 scripts/package-desktop.py
```

Downloads and build outputs default to `.work/`, which Git ignores. Set `VLC_WORK_DIR` to reuse another absolute build directory, and `VLC_JOBS` to choose parallelism. Paths must not contain whitespace. Pinned inputs are in `config/`; the VLC source stays outside this recipe's Git history. Build outputs are not promised to be bit-for-bit reproducible across hosts or paths.

## Scope and provenance

- VLC 3.0.24 at `6de05adcbaf2e8b85fe86aad4169393098628119`.
- LLVM-MinGW 20261202 UCRT; Clang 23.1.7, ARM32/Thumb, Cortex-A9 target.
- Qt 5.6.3 and QtSvg 5.6.3, statically linked into the GUI plugin; VLC's existing contrib patches are retained.
- FFmpeg 8.1.2, MP4/MKV, SRT/ASS, translations and Windows audio/video output.
- Skins2, Lua online scripts, DVD navigation, DVB, Chromecast and automatic updates are disabled in this trial profile.
- No project-specific patch to VLC application code was needed for test1. The work builds the native desktop player rather than the older C#/XAML/UWP application in `vlc-winrt`.

The published test1 package retains all 293 EXE/DLL files from the privately tested package byte-for-byte. English documentation and third-party notices were added for publication. `release/test1-baseline.json` records the original archive hash and every tested PE hash; the repackaged ZIP has its own checksum.

## License and source

New recipe code and documentation in this repository are provided under [GPL-2.0-or-later](LICENSE). Upstream VLC, Qt, FFmpeg, runtime code and other components retain their own licenses; this repository does not relicense them. See [third-party licensing](docs/LICENSING.md).

Each binary release is accompanied by a corresponding-source archive, including the exact VLC sources and contrib patches, dependency source archives, build recipe and runtime sources. The GitHub-generated source ZIP of this small recipe repository alone is not the complete source bundle for the player. Source rebuild/relink instructions are in [BUILD.md](docs/BUILD.md).

All project documentation is maintained in English. Korean text in the sample subtitle is intentional test content.
