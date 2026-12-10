# FIMAS — Third-Party Software Notices

FIMAS (Fluorescence IMaging Analysis Software) is distributed under the **GNU
General Public License, version 3** — see the `LICENSE` file in the package root.

This binary distribution bundles, links, or incorporates the third-party
components listed below. Each component remains under its own license; the full
text of every license is in the `third_party/` folder next to this file. The
copyright notices reproduced there are an integral part of this distribution.

## Why FIMAS is GPL

FIMAS links **FFTW3**, which is licensed under the GNU GPL (v2 or later). A
distributed binary that links FFTW is therefore a combined work governed by the
GPL, so FIMAS as a whole is released under **GPLv3** (compatible with FFTW's
"GPLv2 or later" and with Qt's LGPLv3 option). If a future build needs to be
non-GPL, FFTW would have to be removed or replaced, or a commercial FFTW license
obtained from MIT.

## Components

| Component | Files shipped | License | Notice file |
|-----------|---------------|---------|-------------|
| Qt 6 (Core, Gui, Widgets, OpenGL, OpenGLWidgets, Network, Svg + plugins) | `Qt6*.dll`, `bin/<plugin-dirs>/*.dll` | LGPL-3.0 | `third_party/Qt6.txt` |
| FFTW3 | `fftw3.dll`, `fftw3f.dll` | GPL-2.0-or-later | `third_party/fftw3.txt` |
| HDF5 | `hdf5.dll` | BSD-3-Clause-style (HDF5) | `third_party/hdf5.txt` |
| libaec / SZIP | `aec.dll`, `szip.dll` | BSD-2-Clause | `third_party/libaec.txt` |
| libjpeg-turbo | `jpeg62.dll`, `turbojpeg.dll` | IJG / BSD-3-Clause / zlib | `third_party/libjpeg-turbo.txt` |
| liblzma (xz) | `liblzma.dll` | 0BSD / public domain | `third_party/liblzma.txt` |
| matio | `libmatio.dll` | BSD-2-Clause | `third_party/matio.txt` |
| pugixml | `pugixml.dll` | MIT | `third_party/pugixml.txt` |
| libtiff | `tiff.dll` | libtiff (BSD-like) | `third_party/tiff.txt` |
| xlnt | `xlnt.dll` | MIT | `third_party/xlnt.txt` |
| zlib | `z.dll` | zlib | `third_party/zlib.txt` |
| fmt | `fmt.dll` (if present) | MIT | `third_party/fmt.txt` |
| Eigen | compiled into the application | MPL-2.0 | `third_party/eigen3.txt` |
| nlohmann/json | compiled into the application | MIT | `third_party/nlohmann-json.txt` |
| fast_float | compiled in (via xlnt) | Apache-2.0 / MIT / BSL-1.0 | `third_party/fast-float.txt` |
| utf8cpp | compiled in (via xlnt) | BSL-1.0 | `third_party/utfcpp.txt` |
| FFmpeg (libavformat, libavcodec, libavutil, libswscale) — **only in FFmpeg-enabled builds** | `avformat-*.dll`, `avcodec-*.dll`, `avutil-*.dll`, `swscale-*.dll` (+ their deps) | LGPL-2.1-or-later (GPL if built `--enable-gpl`) | `third_party/ffmpeg.txt` |
| Becker & Hickl SPCM / DCC runtime — **only in rig builds** (`FIMAS_ENABLE_BH_SPC=ON`) | `spcm64.dll`, `dcc64.dll`, `bin/config/spcm.ini` | Proprietary — Becker & Hickl GmbH | `third_party/becker-hickl.txt` |
| Microsoft Visual C++ runtime | `vcruntime140*.dll`, `msvcp140*.dll`, `concrt140.dll` | Microsoft redistributable terms | (see note below) |

## Notes

**Qt (LGPLv3).** Qt is used as unmodified, dynamically-linked DLLs, which lets a
user relink the application against their own interface-compatible Qt build —
satisfying LGPLv3 §4(d)(1). The corresponding Qt source for the bundled version
is available from <https://download.qt.io/official_releases/qt/>. Full terms in
`third_party/Qt6.txt`.

**FFmpeg (LGPLv2.1).** The AVI / video loader is an *optional* component: it is
compiled in only when FFmpeg is available at build time (the CMake option
`FIMAS_HAVE_FFMPEG`). Builds without FFmpeg ship a stub video loader and bundle
no FFmpeg files — in that case this entry does not apply. When present, the
FFmpeg libraries are used as unmodified, dynamically-linked DLLs (so a user can
relink against their own interface-compatible FFmpeg build, satisfying the LGPL),
under the GNU Lesser General Public License, version 2.1 or later. Some optional
FFmpeg components are GPL-licensed; a build configured with `--enable-gpl` makes
those parts GPL — which is compatible with FIMAS's own GPLv3. The corresponding
FFmpeg source is available from <https://ffmpeg.org/download.html>. This software
uses libraries from the FFmpeg project under the LGPLv2.1. Full terms in
`third_party/ffmpeg.txt`.

**Becker & Hickl (proprietary).** The SPC/DCC acquisition backend is an
*optional* component, compiled in only when the build is configured with
`FIMAS_ENABLE_BH_SPC=ON` — the "rig" build. The default build is analysis-only,
links none of it and bundles no B&H files, so this entry does not apply. When
present, `spcm64.dll` and `dcc64.dll` are Becker & Hickl's proprietary runtime,
supplied with their SPCM suite and hardware; they are not part of FIMAS and are
not covered by FIMAS's GPL. FIMAS delay-loads both, so a rig build still starts
and analyses offline when neither DLL is present. Note that the SPCM DLL is
licence-key protected — `SPC_init` verifies a B&H licence number in the Windows
registry — so bundling the DLL does not make acquisition work on a machine B&H
has not licensed. Two open points are recorded in `third_party/becker-hickl.txt`
and should be settled before any rig build is distributed to a third party:
B&H's redistribution terms for the DLLs, and a GPLv3 §7 additional permission
covering the link to a GPL-incompatible library.

**Microsoft Visual C++ runtime.** The `vcruntime140*`, `msvcp140*` and
`concrt140` DLLs are Microsoft's redistributable C/C++ runtime, bundled under the
app-local deployment allowance of the Visual Studio license so FIMAS runs on a PC
without the VC++ redistributable installed. They are not part of FIMAS and are
not covered by FIMAS's GPL license.

**Source code.** As a GPL work, the complete corresponding source of FIMAS must
accompany or be offered with every binary distribution. The canonical source is
the FIMAS git repository; downstream redistributors must preserve this notices
file and provide source per GPLv3 §6.
