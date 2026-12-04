# Building the ARM32 desktop player

## Inputs and prerequisites

The supported build recipe is for Linux x86_64 with Bash, Git, curl, tar/xz, Python 3.10+, a native C/C++ compiler, make and ordinary Linux build utilities. Host tools are installed into the work directory using the 65 URL/SHA256-pinned conda-forge packages in `config/host-linux-64.explicit.txt`. The downloadable LLVM-MinGW toolchain targets ARM32 Windows and requires a sufficiently recent Linux host (its release is built for Ubuntu 22.04).

The original cloud build used Debian 13, five CPUs and approximately 33 GB RAM. Three parallel jobs were used. Reserve ample disk space for Qt, debug information and source archives (roughly 20 GB is a practical starting allocation). No Windows SDK or Visual Studio installation is required for this MinGW route.

```sh
git clone --branch develop https://github.com/che5ya/vlc-rt.git
cd vlc-rt
export VLC_WORK_DIR="$PWD/.work"
export VLC_JOBS=3
bash scripts/setup.sh
bash scripts/configure-desktop.sh
bash scripts/build-desktop.sh
bash scripts/stage-desktop.sh
```

`setup.sh` verifies the VLC commit and toolchain digest, installs frozen host tools, prepares VLC's patched libtool 2.6.2, exports the pinned VLC sources, builds static probes, and builds 19 target dependencies. Downloads use upstream checksums. For target discovery the scripts deliberately use `pkg-config.bin`: conda's `pkg-config` wrapper appends Linux host paths and must not be used for target packages.

The original cloud experiment can be reused with `VLC_WORK_DIR=/workspace/vlc-arm32`. The scripts do not require `/workspace/vlc-winrt` or a Codex-specific checkout. Do not move a configured build directory to a different prefix; start a new work directory instead.

The installed output is under `$VLC_WORK_DIR/build/desktop-stage$VLC_WORK_DIR/target`. The repeated absolute prefix is the normal `DESTDIR` staging layout. Packaging flattens it into the Windows layout used by VLC: EXE/core DLLs at the top, `plugins/`, `locale/`, and `hrtfs/`.

## Test media and packaging

Generating the synthetic sample requires a native host `ffmpeg` with libx264 and AAC encoding. This is only a test-media generator, not a player runtime dependency. The default script uses `/usr/bin/ffmpeg`, or `VLC_SAMPLE_FFMPEG` if set.

```sh
bash scripts/generate-sample.sh
python3 scripts/package-desktop.py --name VLC-3.0.24-Windows-ARM32-test2
python3 scripts/verify-package.py dist/VLC-3.0.24-Windows-ARM32-test2.zip
```

The packager refuses to overwrite an existing package directory. Unstripped staged binaries remain available for debugging; normal packaging removes debug sections only. A release repackage can instead read an existing tested archive using `--tested-archive PATH`; this preserves its PE bytes and verifies the test1 baseline when packaging test1. Do not label newly compiled binaries as the already tested test1.

Static checks cannot establish Windows loader policy, API availability or rendering behavior. `build-probes.sh` is also compile/static validation only unless its outputs are separately run on a Windows ARM32 device.

For publishing, first run `python3 scripts/prepare-release-sources.py`, commit the reviewed recipe, and run `python3 scripts/source-bundle.py --name PACKAGE-NAME`. Creating the source archive requires Python 3.12+ (the pinned host prefix includes Python 3.12). Upload that archive with the player and checksums. The source helper verifies the official LLVM source asset digest and exact Git revisions; it does not disable TLS or change dependency hashes.

## Corresponding source and relinking

Download and extract the `*-sources.tar.gz` asset and verify it against `SHA256SUMS`. It contains:

- `recipe/`: this build recipe and English instructions;
- `work/sources/vlc/`: exact VLC source export, with its upstream contrib recipes and all applied dependency patches;
- `work/downloads/`: the 19 checksummed dependency source archives;
- `work/build/host-tools/`: source archives for the patched host libtool build;
- `runtime-sources/`: LLVM source, the exact MinGW-w64 toolchain source and the LLVM-MinGW build scripts.

```sh
cd VLC-3.0.24-Windows-ARM32-test1-sources
export VLC_WORK_DIR="$PWD/work"
bash recipe/scripts/setup.sh
bash recipe/scripts/configure-desktop.sh
bash recipe/scripts/build-desktop.sh
bash recipe/scripts/stage-desktop.sh
```

Host tool packages and the pinned compiler binary may still be downloaded; their pins are included. The bundle contains source and patches for target components, not a preinstalled Linux development environment.

To rebuild with a modified Qt, first let `setup.sh` unpack/build the source, modify `$VLC_WORK_DIR/build/contrib-armv7/qt`, remove the `.qt` and `.qtsvg` completion markers in the contrib build directory, then rerun `build-contrib.sh`. Force the desktop player to relink (for example, `build-desktop.sh clean`, followed by configure/build/stage). Keep the original archives and upstream checksum records intact; maintain your modifications as separate patches or edited working sources. Full application and library source are provided for this rebuild/relink route.

## Trial profile choices

Test1 prioritizes the original Qt desktop interface and local MP4/MKV playback with subtitles. Optional features were deferred to limit the initial dependency set and the number of paths requiring device verification. These choices are not evidence that ARM32 cannot support the features, nor measurements of a playback-speed improvement.

| Feature | Setting and reason |
| --- | --- |
| Skins2 | `--disable-skins2` omits the alternative skinnable interface while retaining the original Qt interface. |
| Lua scripting and extensions | `--disable-lua` omits the Lua runtime and script-based extensions, service discovery and online playlist handlers. This affects more than online scripts. |
| DVD reading and navigation | `--disable-dvdread --disable-dvdnav` defers the DVD libraries and disc/menu input paths while the trial focuses on ordinary media files. |
| libdvbpsi-based MPEG-TS support | `--disable-dvbpsi` omits this dependency and VLC's associated native TS mux/demux modules. This can affect local `.ts` files as well as broadcast streams; calling it only "DVB" is imprecise. It does not remove the included DVB subtitle decoder. |
| Chromecast | `--disable-chromecast` defers casting and its protobuf library/compiler requirements and receiver testing. |
| Automatic update checks | `--disable-update-check` avoids using VideoLAN's upstream updater for this unofficial ARM32 package. Updates for this build are distributed manually through this repository's Releases. |

Re-enabling a feature requires a separate build with its dependencies and appropriate device tests. The tested test1 binaries are preserved unchanged.

## Known build details

- `prepare-vlc-source.sh` supplies `src/revision.txt` for a source export without `.git`.
- MinGW v14.0.0 is fetched from the verified VideoLAN `mingw64/` mirror because the recipe's `winpthreads/` mirror path returned 404.
- Libtool warns about host-path translation for its temporary uninstalled Windows launchers. The packager uses the installed real EXEs, never those launchers.
- Plugin cache generation is skipped by the upstream cross-build. Runtime plugin discovery/cache behavior must be checked on the device.
- The test1 release was built with the full Qt UI and NLS enabled. The earlier engine-only experiment is not the release profile.
