# FIMAS

**Fluorescence Imaging Microscopy Analysis Software** — a full-scale analysis
suite for fluorescence images and photon-counting data from confocal and
multiphoton microscopes. C++/Qt port of the original MATLAB FIMAS.

© 2026 Kaiyu Zheng. Free software under the
[GNU General Public License v3](https://www.gnu.org/licenses/gpl-3.0.html), with
ABSOLUTELY NO WARRANTY.

---

## What it does

FIMAS holds data in three kinds and keeps each in its own form for as long as it
can:

- **nD-data** — a dense n-dimensional array (integer or float). Axes carry
  **roles** (x, y, z, frame/T, channel, TCSPC decay, parameter) rather than fixed
  positions, so one set of machinery handles an image, a Z-stack, a time-lapse, a
  multi-channel movie or a FLIM decay cube.
- **SPC-data** — a single-photon-counting event list: micro-time (arrival within
  the laser period), macro-time, and position reference. Sparse, and far smaller
  than the equivalent dense cube at low count rates. Geometry (flip, shift,
  rotate, crop) is applied to the position references directly, and many
  analysers read the stream **event-natively** — it is expanded to an image only
  for display, or when an operation genuinely needs the dense form.
- **Point data** — a table (scatter table) with a row per point: localisations,
  photons converted to points, phasor and parameter clouds, the events and peaks
  an analyser finds. Point data stays point data: the operations that apply to it
  work on the rows, and binning to an image (*Points → Grid*) is always an
  explicit step.

**Imports:** Becker & Hickl (`.sdt`, and `.spc`, with its `.set` when there is
one), PicoQuant
`.ptu`, Zeiss (exported TIFF), Bio-Rad (`.pic`, `.lse`), Olympus (`.oib`, `.oif`),
Leica (`.lif`, `.lof`), Femtonics (`.mes`, `.mesc`), Bruker/Vutara localisation
exports, Axon pCLAMP (`.abf`, `.atf`), TIFF, common raster images, video, Excel,
delimited text, FIMAS's own `.fimas` items, and the MATLAB FIMAS's `.edf`, `.daf`
and `.fim`.

**Analysis:** phasor, multi-exponential lifetime fitting, gated intensity,
ΔF/F₀ and ΔF/R, anisotropy, FCS/FCCS/FLCS, photon-counting statistics, burst
search, diffusion and flux mapping, FRAP, PCA, point-source localisation, and
more — each with its own manual.

**Live acquisition:** Becker & Hickl SPC-830 streaming (in the rig build) with
live intensity, decay, phasor, FIDA, MCS, FCS and MCS-TA monitors. Every build
has a simulated source, so the live workspace can be tried without hardware.

---

## Quick start

1. **Install.** Unpack the release ZIP anywhere and run
   `bin\fimas_viewer.exe`. There is no installer and nothing is written outside
   the folder and your user profile. 64-bit Windows 10 / 11 (version 1903 or
   later for file and folder names outside plain ASCII); 8 GB RAM recommended,
   more for large TCSPC stacks.

2. **Open some data.** *File ▸ Import Data…*, or the import button above the
   Data Tree. Many formats offer an import dialog (units, series or measurement
   selection); the choices apply to the whole batch when you import several
   files at once. A file that gives no pixel size is shown at 1 µm per pixel,
   and FIMAS says so (the Output log, the dialogs, the Metadata's
   `pixel_scale` row); set `dX_um` / `dY_um` / `dZ_um` in the **Metadata**
   panel to make it known.

3. **Look at it.** The item appears in the **Data Tree** on the left and is shown
   in **Panel A**. The **Display** panel on the right controls contrast,
   colormap, and which axis is mapped where. Turn on **Panel B** to compare two
   items side by side. The copy button beside an image's or a trace's export
   puts its values (tab-separated) or its picture on the clipboard.

4. **Draw an ROI.** The drawing tools are in the **ROI Manager** panel, which
   also lists the ROIs; they are stored with the item and travel with it through
   operations.

5. **Run something.** Operations are in the **Operator** and **Analyser** menus;
   each dialog has a *Help* button with the operation's own reference text. Each
   produces a **new item** in the tree, under its source, with the parameters
   used stored alongside — so a result is reproducible and its ancestry is
   visible (the **Pipeline** panel shows the graph). Lengths in a dialog read
   µm; the **µm | px** switch at its top right sets them in pixels instead. Alt+double-click a result
   (or right-click ▸ *Re-open the operation that made this*) to re-open the
   dialog with the settings that produced it.

6. **Save the session.** *File ▸ Save Session…* writes everything — items, tree,
   ROIs and the operation graph — to a single `.fimas_session` file. FIMAS also
   autosaves in the background, and offers to restore the autosave at the next
   start.

If something goes wrong, [Known issues](docs/FIMAS_Known_Issues.md) says what is
already known and which files to send with a report.

*Help ▸ Manual* (F1) opens the short manual, `docs/FIMAS_Manual.pdf`. For the
operations, start with [the Operations manual](docs/FIMAS_Operations_Manual.md),
which explains the shared framework and indexes a page per operator.

---

## Documentation

| Document | What it covers |
| --- | --- |
| [Operations manual](docs/FIMAS_Operations_Manual.md) | The framework + one page per operator, in `docs/manual/`. |
| [How FIMAS thinks](docs/manual/FIMAS_Manual_HowFimasThinks.md) | The ideas the program is built on, in a few pages. |
| [Batch processor](docs/manual/FIMAS_Manual_BatchProcessor.md) | Pipelines, macros and the command line (`fimas run`). |
| [Large data](docs/manual/FIMAS_Manual_LargeData.md) | Memory and time per kind of data and operation; what happens at the limit. |
| [ROI manual](docs/FIMAS_ROI_Manual.md) | Drawing, storing and analysing regions of interest. |
| [Display panel](docs/FIMAS_Display_Panel.md) | Contrast, colormaps, axis mapping, navigation. |
| [Compatibility](docs/FIMAS_Compatibility.md) | Which files and sessions of earlier versions open. |
| [Known issues](docs/FIMAS_Known_Issues.md) | Known issues and limits; how to report a problem. |

The documents above are in the release ZIP. In the source repository only:

| Document | What it covers |
| --- | --- |
| [Deployment guide](docs/FIMAS_Deployment_Guide.md) | Packaging and shipping a build. |
| [Developer guide](docs/FIMAS_Developer_Guide.md) | Architecture, the plugin model, how to add an operator or loader. |
| [Beta checklist](docs/FIMAS_Beta_Checklist.md) | What is verified before a beta goes out. |

---

## Building

Windows / MSVC is the supported build and test target; the core and its tests
also build on Linux with GCC.

```
cmake --preset release
cmake --build build/release --config Release
ctest --preset release
```

`build.bat` does the three in one (in `build\`, not the preset's
`build\release`) and writes its logs to `output\`;
`package.bat release` builds clean, runs the tests and produces the
distributable ZIP. Qt 6 comes from a Qt installation; the other dependencies
come through vcpkg (`vcpkg.json`): Eigen, HDF5, FFTW, libtiff, matio, pugixml,
xlnt, nlohmann-json, stb, zlib, FFmpeg, GoogleTest.

The standard package has the simulated acquisition source only. In the rig
build (`package.bat rig`), Becker & Hickl hardware support is delay-loaded — it
still runs on a machine without the SPCM drivers, and reports the missing DLL
only if you try to acquire.
