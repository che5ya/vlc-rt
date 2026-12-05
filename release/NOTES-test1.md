Initial unofficial **VLC 3.0.24 native Windows ARM32 desktop** trial, including `vlc.exe` and the original Qt interface.

### Device tests

**Surface RT testing passed on Windows 10 RT Enterprise build 15035. Windows RT 8.1 is awaiting a retest after system updates.** On December 5, 2026, the owner reported a missing UCRT DLL after downgrading to RT 8.1, while Windows updates were incomplete. This supersedes the earlier RT 8.1 success entry.

| Device / OS | Result |
| --- | --- |
| Surface RT / Windows 10 RT Enterprise build 15035 | Test passed; owner confirmed |
| Surface RT / Windows RT 8.1 | Missing UCRT DLL during startup; system updates incomplete; retest pending |
| Surface 2 / Tegra 4 | Target; not tested |

Follow-up logs and media-specific results will be added to the repository's device test record.

For the reported `api-ms-win-crt-stdio-l1-1-0.dll` error on RT 8.1, complete the applicable Windows updates and restart before retesting. The player requires an OS-compatible ARM32 UCRT; x86, x64 and ARM64 runtime packages do not match it. Resolving this dependency alone does not establish full player compatibility.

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

This is a **pre-release**. The binaries are unsigned and require compatible ARM32 UCRT/system APIs. No Microsoft runtime installer or security/boot changes are included. Skins2, Lua scripting/extensions, DVD reading/navigation, libdvbpsi-based MPEG-TS support, Chromecast and automatic update checks are disabled in this local-media trial profile. The repository's build instructions explain these profile choices.

This project is independent of VideoLAN. Upstream licenses and notices are preserved. See the repository's `docs/LICENSING.md` and the package's `licenses/` directory.
