Initial unofficial **VLC 3.0.24 native Windows ARM32 desktop** trial, including `vlc.exe` and the original Qt interface.

### Surface RT execution test

**The initial execution test passed on Surface RT, according to the user's report on December 4, 2026. No errors were observed.** The previously confirmed OS is Windows 10 RT Enterprise build 15035.

The user did not have time to test other videos. Exact media, test duration, logs and hardware-decoder status were not supplied. This result does not establish broad codec coverage, 720p/1080p performance, long-duration stability, or Windows RT 8.1/8.0 compatibility. Those remain explicit project targets and follow-up tests.

### Download

- **Player:** `VLC-3.0.24-Windows-ARM32-test1.zip`
- **Corresponding source:** `VLC-3.0.24-Windows-ARM32-test1-sources.tar.gz`
- **Checksums:** `SHA256SUMS`

Extract the entire player ZIP to a writable folder. Run `Play-Sample.cmd` for the included H.264/AAC clip and Korean subtitle, or `Start-VLC.cmd` to choose your own media and collect logs. `vlc.exe` can also be opened directly. Close VLC before collecting `logs/standard/REPORT.txt`. Include the exact Windows error if startup fails.

The software comparison launcher disables hardware decoding and uses GDI output; it is a diagnostic fallback and can be slower.

### Build and package evidence

- VLC source: `6de05adcbaf2e8b85fe86aad4169393098628119` (3.0.24).
- LLVM-MinGW 20261202 UCRT / Clang 23.1.7; Qt/QtSvg 5.6.3; FFmpeg 8.1.2.
- Desktop build, staging and ARM32 static checks completed successfully.
- All **293 EXE/DLL files are byte-for-byte identical to the device-tested trial**. Publication repackaging adds English documentation and third-party notices; the ZIP checksum therefore differs from the earlier private test ZIP.
- All 293 PEs passed ARMNT/PE32/subsystem 6.2/Thumb checks. All 289 plugin entry points and 3,880 imports from bundled core DLLs passed the original symbol audit; those binaries are unchanged.
- ZIP CRC, file hashes and the tested-binary baseline are checked before publication.

The source asset contains the exact VLC source and contrib patches, 19 dependency source archives, the build/relink recipe and toolchain/runtime sources. GitHub's automatic source ZIP for this recipe repository is not the complete player source bundle.

### Limits

This is a **pre-release**. The binaries are unsigned and require compatible ARM32 UCRT/system APIs. No Microsoft runtime installer or security/boot changes are included. Skins2, Lua online scripts, DVD navigation, DVB, Chromecast and automatic updates are disabled in this local-media trial profile.

This project is independent of VideoLAN. Upstream licenses and notices are preserved. See the repository's `docs/LICENSING.md` and the package's `licenses/` directory.
