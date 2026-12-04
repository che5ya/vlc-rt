# Licensing and source distribution

This is an unofficial VLC build recipe, not an assertion of ownership over VLC or its dependencies. Keep upstream copyright notices. The new recipe code and project documentation use GPL-2.0-or-later; upstream files retain their original terms.

The Windows VLC entry point and original Qt interface identify themselves as GPL-2.0-or-later. libVLC/core identify themselves as LGPL-2.1-or-later. The built FFmpeg 8.1.2 configuration reports LGPL-2.1-or-later, with `CONFIG_GPL=0`, `CONFIG_NONFREE=0` and `CONFIG_VERSION3=0`. Qt 5.6.3 includes LGPL 2.1/3 licensing and additional notices/exceptions, with other terms in individual bundled components. The release includes their texts and notices; merely applying the recipe repository's LICENSE to everything would be incorrect.

Qt and several dependencies are statically linked. The source release supplies the application, library source, dependency patches and build/relink recipe so recipients can rebuild with modified libraries. The GitHub auto-generated source archive of this recipe alone is not a substitute. See [BUILD.md](BUILD.md) for the source-bundle layout and relinking procedure.

## Included component families

The exact source archives and SHA512 checksums are in `config/contrib-sources.json`. They cover FFmpeg, Qt/QtSvg, gettext, libass, libebml, libmatroska, libiconv, fontconfig, FreeType, FriBidi, HarfBuzz, GSM, libxml2, OpenJPEG, libpng, UTFCPP, MinGW-w64/winpthreads and zlib. Notices are collected in the binary release's `licenses/third-party/`; the source bundle preserves the original source distribution notices and headers.

The LLVM-MinGW compiler and its linked runtime code have their own notices, including Apache-2.0 with LLVM Exceptions and MinGW-w64 component terms. Runtime source pins and notices are included. Host-only conda packages are downloaded for building and are not shipped as part of the Windows player. The Microsoft UCRT implementation, Visual Studio and Windows SDK binaries are not included; the player relies on the device's system runtime.

## Release practice

- Publish the player ZIP, corresponding-source archive and SHA256SUMS together.
- Preserve original notices and document additional modifications. Test1 uses VLC's existing contrib patches; it adds no project-specific application-code patch.
- Identify the build as unofficial, with device support limited to the actual evidence in DEVICE_TESTS.md.
- Retain source archives matching each release; do not point only at an unrelated or moving upstream branch.
- Names and logos have trademark considerations separate from copyright licensing. This project does not claim VideoLAN endorsement.

This record describes the technical source and notice packaging. It is not a legal opinion or a certification of every possible distribution use.
