# ScanReconstruct

Turn recorded scanner **positions** into an image. Subsumes MATLAB
`data_scanpos2img` (mirror position channels plus PSF scatter) and
`data_scan2img` (scan-line pattern).

## At a glance

**What it is for.** ScanReconstruct turns a position-encoded acquisition (galvo
mirror traces, scan-line patterns, spirals) into an image. It takes dense data
with mirror or scan-line metadata, and photon data with a scan-line geometry,
whose decay axis is kept.

**When to use it — and when not.** Use it on a raw scan item before any image
analysis: run it with the defaults and refine only where they guess wrongly.
Point tables are refused. The `pattern` source refuses a line cropped along its
scan axis: use `source: mirror` for that. Some refusals give their reason in
the progress message and on the console only, not as the standard refusal: the
cropped line, an image, photon or event reconstruction that fails, and a scan map
(`apply_map`) that cannot be loaded or places no photons. A `save_map` file
that cannot be written is reported on the console only, and the image is still
made.

**Choosing the parameters.** `source: auto` uses the recorded galvo channels
when the file has them, and the stored pattern otherwise. Choose `method` from
the sampling: `histogram` when the samples are dense on the grid, `scatter` when
the path is sparse and a fine grid must stay filled. `dx` and `dy` are the pixel
size in µm. `0` is automatic, and what that means depends on the source: with
the **mirror** source about 1024 pixels across the scanned field, whatever its
size; with the **pattern** source, for photons and for `output: event` a third
of the PSF's σ (a photon table remapped through `apply_map` follows the mirror
rule) — or, for a `histogram` / `splat` image of an area scan, the pattern's
own fill when that is coarser: the finest pixel at which under 1 % of the
pixels inside the scanned area (the samples' convex hull, a cell in from its
edge) get no sample (1.4.2: a spiral's turns left holes between them at the
PSF's third — 46 × 47 pixels with holes where 16 × 17 fill). A ring, an arc or
a line is not an area scan — it never fills the inside of its outline — and
keeps the PSF's third. The result's note says the grid, the pixel it used and,
for an area scan, how many pixels inside the scan got no sample
(`root|result|ScanReconstruct|dx`, `dy`, `unsampled`, `in_scan` carry the
numbers on a cartesian histogram / splat image of the pattern; a scatter, a
polar or a kymograph output has no such note). On a
movie the automatic pixel of the mirror source is usually far too fine — see
*How large the result is, and how long it takes* — so give `dx` and `dy`. The
rest are in the *Parameter reference* below. One parameter is read but is not in that table:
`event_grid_max` (default 8192, at least 16), the largest grid per axis for
`output: event`. In a batch the one-line description of a step shows `mirror`
when `source` is not given, although the default is `auto`.

**What you get, and how to read it.** One child per scan pattern, named
`<input>_recon`, or `<input>_recon_<pattern>` when there are several. **A cell
that no sample fell in is missing** (NaN) *(1.5.0, increment 149c)* — the corners
outside a spiral in every frame, the cells a sparse scan misses frame by frame
on a fine grid — and every analyser leaves a missing sample out; until 1.5.0 it
read 0, a fake measurement (24 % of Kai's DF0163 reconstruction, 36 % of
DF0086's — 111 cells outside its spiral and ~48 a frame the spiral missed; a detector took the cells that changed from frame to frame for events,
dF_R's and Detrend's noise laws were anchored at I = 0, Eventfinder2D's
smoothing blurred the zeros into the edge pixels, and PSDiffusion2D read the
cells the spiral missed inside the cloud as dips: DF0086's D_glob 172 with the
zeros, 154 with them missing). A raw sample that is itself missing (a frame
Detrend wrote missing) is left out of every mode. With `scatter` a 0 photon
count inside the scan's footprint — the cells the beam visited or its photons
reached, in any frame or channel — is a count; only the cells outside it are
missing. The note counts the cells outside the scan and the
cell-frames the scan did not reach. `phase_map` adds `<movie>_phase`; see
*Phase map* below.

## In detail

Two sources of position:

- **mirror** (what the default, `auto`, picks when the galvo channels were recorded) — the galvo feedback channels. The X and Y mirror
  channels carry the true position as a float, which is what makes this
  necessary at all: the pixel/line clocks say *which* sample, not *where*.
  Defaults for the channel indices come from `datainfo.mirror_scan`.
- **pattern** — the programmed scan-line pattern from `datainfo.scan_line`.

Three ways to lay the samples onto a grid (`method`):

- **histogram** — accumulate samples into grid cells (`opmode` picks the
  aggregation). Fast, and the right choice when the sampling is dense.
- **scatter** — turn each sample into `i_scaling` × (intensity − `bglev`)
  photons (at least one when it is above `bglev`, none otherwise), each moved by a Gaussian of the PSF (`psf_fwhm`), and
  count them per cell. Better when the path is sparse relative to the grid, e.g.
  a spiral or random-access scan.
- **splat** — share each sample among the four nearest cell centres by
  bilinear weights, a weighted mean (no PSF).

`coords` handles a polar (spiral) scan as well as cartesian. `dx`/`dy` set the
output pixel size; at 0 the mirror source (and a photon table remapped through
`apply_map`) takes about 1024 pixels across the field, and the pattern source,
other photon input and `output: event` a third of the PSF's σ — a histogram or
splat image of the pattern the pattern's own fill when that is coarser. A polar
image from the mirror source is 1024 angles × 1024 radii whatever `dx`/`dy` say.

## How large the result is, and how long it takes *(1.4.0, increment 79)*

**A movie is its grid times its frames, whatever the scan put in it.** A spiral
of 320 samples per sweep, 4 µm across, reconstructed at the automatic pixel is
1027 × 1027 pixels per sweep — 4 nm pixels, of which at most 320 hold a sample
— and every stored sweep is a frame: 341 sweeps are 1.44 GB, 5000 sweeps 21 GB.
At 0.25 µm (the spiral's own pitch) the same 5000 sweeps are 18 × 17 pixels
and 6 MB. The dialog says which it will be: after *Refresh preview* the note
under the picture reads `Apply at these settings: 1027 × 1027 px × 341 frames =
1.34 GB` (the viewer's GB is 1024³ bytes), in orange when the item size limit
(Settings) would refuse it.

**Where the time goes** (measured on two cores, the same spirals; where two
times are given the first is from a dialog, which uses every core for the one
item, and the second in a batch, which gives each item one core):

| | 0.2.162 | 0.2.163 |
| --- | --- | --- |
| 200 sweeps at the automatic pixel (1027 × 1027 × 200, 0.84 GB) | 2.4 s, 1.7 GB at the peak | 0.4 s / 0.5 s, 0.84 GB |
| 5000 sweeps at 0.02 µm (196 × 190 × 5000) | 2.3 s | 0.5 s / 0.55 s |
| 5000 sweeps at 0.25 µm, `histogram` | 0.16 s | 0.10 s / 0.12 s |
| the same, `splat` | 0.19 s | 0.13 s / 0.17 s |
| the same, `scatter`, 100–150 counts per sample (2 × 10⁸ photons) | 7.3 s | 1.3 s / 2.3 s |
| the same, `output: event` | 7.7 s | 2.3 s / 2.5 s |
| pattern source, `scatter`, 1.2 × 10⁸ photons | 5.5 s | 0.85 s / 1.6 s |

`histogram` and `splat` were never slow; what was is the size of the movie,
and the photons of `scatter` and `output: event`.

*The size.* Until 0.2.162 the movie was built in a buffer of its own and
copied, voxel by voxel, into the array the item keeps — twice the memory, and
at a fine pixel nearly all of the time. It is now deposited straight into the
item's array, frame by frame, the frames in parallel when the operation runs
from a dialog (a batch already runs its items in parallel). `histogram` and
`splat` give the same values as before, to the bit.

*The photons.* The time of `scatter` and of `output: event` is the number of
photons: `i_scaling` × the intensity above `bglev`, summed over every sample.
`scatter` draws two normal deviates for every one of them; they now come from
a generator made for it (a third of the time a photon), and the photons of a
frame — or, when there are few frames, of each stretch of 4096 samples of a
frame — are placed on every core at once. **`scatter` gives another draw of
the same photons** than 1.3.1 did: each stretch has its own random stream,
keyed by a fixed seed, the frame and the stretch, so the image is the same on every machine
and however many threads make it; a cell now also counts past 2²⁴ photons (a
float added 1 at a time stops there). The table of `output: event` is counted
first and then written in place, the frames in parallel: the same table as
before, to the photon. At the 12-bit counts of a real PMT channel an
`i_scaling` of 1 is thousands of photons per sample — a 3 M-sample recording
is then some 10⁹–10¹⁰ photons, ten seconds to two minutes a core even now;
scale it down (`i_scaling` 0.05–0.1 is still a hundred photons and more a
sample, and a tenth to a twentieth of the time).

**The preview** *(the dialog)*. *Live* is off as the dialog comes up: nothing is
reconstructed until *Refresh preview* is pressed (or *Live* is turned on, which
reconstructs on every change). The preview is made beside the window, not in
it: the dialog and the rest of FIMAS answer while it is made, the note counts
the percentage, the button reads *Stop preview*, and with *Live* on a change of
the settings meanwhile stops it and starts again with the new ones (with *Live*
off it runs to the end on the settings it began with). (Until 0.2.162 the
window made it itself — once as the dialog opened, and on every change for any
scan under 3 M samples — and answered nothing meanwhile. On Windows a window
that does not answer for five seconds is replaced by a ghost, and the ghost of
the main window can come in front of the dialog it owns: the likely way the
dialog "went behind sometimes" — likely, because it could not be reproduced
off Windows; if it still happens with the window answering, it is something
else and is to be reported.) The
preview is one frame of all sweeps at no more than 512 pixels across, through
the same code as Apply (the pattern source shows no preview when its grid would
be wider; a larger dx, dy brings it back).

**A movie from a spiral (or any sparse) scan.** The mirror source puts every
sample exactly where the galvo was, but between sweeps the same point of the
path lands in different grid cells: measured on the iGABASnFR3 spirals at
0.4 µm cells, 50–75 % of the visited cells are empty in about half the sweeps,
and an empty cell of a `mean` image reads **0**. A detector reads those 0 ↔ F
jumps as events (341 of them on one trial, all at p_false 1). The pattern
source keeps each cell's samples the same in every frame, so a cell is either
always data or never — **but it cannot place a line cropped along its scan
axis** (it lays the whole path over the samples it is given; measured on a
composite of two spirals, one spiral's samples came back as both boutons), so
it refuses one (40b; Crop records what the item keeps). For a cropped line use
**mirror**, at a cell no finer than the spiral's pitch, or **mirror** with **scatter**, which
renders every sample as a PSF and keeps a fine grid filled and smooth — Kai's
setting on the 150920 iGlu spiral was scatter at 0.05 µm, and PSLocalisation
allows for the pixels that a PSF rendering makes share their noise.
PSLocalisation also treats a 0 on an otherwise-bright pixel as a missing
sample (40b), so the mirror source's empty cells no longer pull its fit — and
so does PS Diffusion 2-D on a movie since 0.2.164 (it fitted them as
measurements before: 70 ± 40 for a true 40 with a third of the cells missed).

**`opmode` — mean by default (1.4.2), and a saturation level.** `mean` holds
each cell at the mean of the samples that fell in it: an intensity image on the
detector's scale whatever the pattern's sampling density (a spiral samples its
centre many times over, and a sum brightened it). `sum` adds the samples, so a
cell's value is as many times the signal as it has samples: at a coarse pixel
a cell of an unsaturated 16-bit scan reads several times 65535. An analyser
that leaves out samples at or above a saturation level (PSDiffusion, PS
Diffusion 2-D: 65535 as they come up) then leaves out the bright part of a
`sum` picture; with `mean` the scale is the detector's and 65535 is its
ceiling. PS Diffusion 2-D warns when the data goes past 1.5 × its level
(0.2.164). (`sum` was the default up to 1.4.1: a recorded step that names no
`opmode` now reconstructs the mean.)

**The dialog's `auto` source (1.4.2).** The dialog resolves `auto` as the
operation does — the mirror positions when the item recorded its galvo
channels, else the stored pattern. Up to 1.4.1 it took `auto` for mirror and a
line scan without galvo channels stopped with "mirror reconstruction needs
valid scx/scy channels" although its pattern was there; `pattern` had to be
pressed. The preview's note carries the grid, the pixel and the holes as the
result's does.

**The dialog (40b).** The chosen option of every button row is shown in green
(in the dark theme a checked button was one shade lighter than its neighbours
and only the focused one had a frame — a walk-through reconstructed with
`split` and then `sum` without seeing either); the channel buttons carry the
channel's name (`0 UG`, `3 ScX`) when the item knows it.

**The time axis.** The output's frame time is the input's row time × rows per
frame, and its origin the first row's time (so a 4 ms spiral sweep gives 4 ms
frames). Before 0.2.114 it was written as 1, and every millisecond setting of a
downstream detector was off by the sweep time. The mirror path also keeps the
source's channel names on the signal channels.

**The space axes (1.3.0, increment 58).** Pixel i of the output sits at
origin + i·step — its CENTRE, the convention of every loader, finder and
localiser (Kai's ruling, 2026-09-29). The binning grid starts one pixel below
the lowest in-field sample, so the origin is that low edge plus half a pixel.
Until 0.2.140 the origin was the low edge itself: everything read off a
reconstructed movie by coordinate (Eventfinder2D's rows, PSLocalisation's sites,
an ROI placed in µm) was half a pixel low in x and y. Polar grids follow the
same rule (r and θ of a bin are its centre).

## Phase map *(1.2.0, increment 41)*

**Phase map** (`phase_map`, off by default; a checkbox on an ND input) also
emits `<movie>_phase`: X × Y × {phase_ms, hits} — each pixel's mean time after
the frame start (the sample dwell × the mean within-frame sample index, from
the same scan map the image was binned through) and the number of samples that
hit it over the recording. A spiral visits a pixel once per frame in a short
run of consecutive samples, so a pixel's samples all share one time to within
the run's length (~0.1 ms): frame time + phase. A per-pixel-time fitter
(PSDiffusion2D event mode) reads it for a movie whose raw scan is not in the
session; a movie reconstructed in this session needs no phase map — the
analyser re-derives every sample from the raw scan through the graph
(`ops/scan_movie_samples.h`), which also gives the inverse map (pixel → its
samples, `pixel_sample_index`) a display link can use.

## Batch parameters

```json
{ "source": "auto", "coords": "cartesian", "method": "histogram",
  "scx_ch": -1, "scy_ch": -1, "signal_ch": [],
  "dx": 0, "dy": 0, "bglev": 0, "i_scaling": 1, "psf_fwhm": 0.45,
  "opmode": "mean", "phase_map": false }
```

<!-- examples:begin ScanReconstruct -->
## Worked examples on the template data kit: ScanReconstruct

No worked example on the kit yet.

<!-- examples:end ScanReconstruct -->










<!-- parameters:begin ScanReconstruct -->
## Parameter reference: ScanReconstruct 1.5.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `apply_map` | string | `""` |  | SPC/event input: remap each photon through the recorded ScanMap in this .fmap file (true measured galvo geometry) → t·X·Y·(T) with decay preserved; replaces the calculated pattern-path reconstruction. |
| `bglev` | number | `0` |  | event output: the background level subtracted before intensity is turned into photons |
| `cluster_eps` | number | `0` |  | spatial clustering distance (µm) for region_mode=auto; 0 = from PSF |
| `cluster_min_density` | number | `0` |  | per-cell occupancy floor 0..1 for auto clustering; drops the sparse transit/fly-back chain so dwell ROIs joined by it don't merge. Raise to ~0.2-0.4 if ROIs fuse |
| `coords` | string | `"cartesian"` | `cartesian`, `polar` | the output grid: cartesian (x, y) or polar (angle, radius; for spiral scans) |
| `dx` | number | `0` |  | output pixel size along X in um; 0 = automatic: with the mirror source about 1024 pixels across the scanned field whatever its size (a movie of every stored frame at that size can be very large - give dx and dy), with the pattern source and for photons a third of the PSF's sigma (capped by grid_max) - or, for a histogram / splat image of the pattern, the pattern's own fill when that is coarser (the finest pixel at which under 1 % of the pixels inside the scan get no sample; the note says the grid and the holes) |
| `dy` | number | `0` |  | output pixel size along Y in um; 0 = automatic, as dx |
| `event_base_ns` | number | `0.1` |  | event output: micro-time bin width (ns) of the synthetic decay axis. Channels occupy adjacent bins (k → bin k); this only sets the axis calibration (dt), so the phasor's laser-period default (dt·n_t) auto-resolves to exactly N bins and the channels sit evenly spaced. |
| `event_dwell` | number | `0.0` |  | event output: macro-time (µs) per acquired sample. 0 (default) = derive the real pixel dwell from the scan metadata (total acquisition time ÷ total samples, else frame time ÷ samples/frame) so each photon's macro-time is when it was actually sampled; >0 overrides it explicitly. |
| `frames` | integer | `0` |  | galvo-image output: number of output time frames (0 = the loader's stored frame count). Override to set it explicitly — e.g. assemble a ribbon/zigzag area scan's stored lines into the right number of full frames (frame structure is acquisition metadata, not auto-detected). |
| `grid_max` | integer | `4096` |  | max output grid size per axis — a RAM guard for the dense nx×ny×frames×channels float array (4 bytes/cell). Applies to the ND image path: dx/dy=0 auto-resolves to ~1024 px/axis, and a finer manual dx is honoured up to this ceiling (a too-fine dx is coarsened to keep the whole FOV). Raise if you have memory. |
| `i_scaling` | number | `1` |  | event output: photons emitted per intensity unit above bglev |
| `method` | string | `"histogram"` | `histogram`, `scatter`, `splat` | image formation: histogram = sum or mean into cells (a cell no sample fell in is missing - NaN - since 1.5.0; it read 0), scatter = every sample drawn as a PSF of psf_fwhm (a fine grid stays filled; a cell outside the scan's footprint - the cells the beam visited or its photons reached in any frame - is missing, a 0 count inside it is a count), splat = PSF-weighted |
| `opmode` | string | `"mean"` |  | histogram method: how the samples of one cell combine - mean (default: an intensity image whatever the pattern's sampling density), sum (the counts), max or min |
| `output` | string | `"image"` | `image`, `event` | image = dense float grid (capped by grid_max); event = sparse photon table where each channel's intensity above 'bglev' emits round(i_scaling·(I-bglev)) photons, each channel encoded as an ADJACENT micro-time bin (channel k → bin k) so the decay axis is just N bins and the channels land at evenly-spaced (equilateral) phasor angles. Sparse → fine dx/dy needs no large allocation; enables phasor channel-mixing. |
| `phase_map` | boolean | `false` |  | mirror image output: also emit <movie>_phase, an X x Y x {phase_ms, hits} sibling with each pixel's mean time after the frame start (from the same scan map the image was binned through) and its sample count. What a per-pixel-time fitter (PSDiffusion2D event mode) reads for a movie whose raw scan is no longer in the session; a movie made in this session needs no phase map - the analyser re-derives the samples |
| `psf_fwhm` | number | `0.45` |  | the PSF's full width at half maximum in um: the width each sample is drawn with (scatter), and the automatic pixel size of the pattern source and of photon input |
| `recon_type` | string | `"auto"` | `auto`, `cart`, `polar`, `line`, `point` | per-pattern reconstruction; auto picks from the scan geometry |
| `region_mode` | string | `"auto"` | `auto`, `manual` | mirror source with no pattern metadata: auto = spatial clustering of scx/scy; manual = explicit regions |
| `save_map` | string | `""` |  | ND/intensity input: also write the MEASURED ScanMap to this .fmap file (single-pattern only) so it can later be applied to the corresponding TCSPC photons. |
| `scx_ch` | integer | `-1` |  | mirror source: the channel holding the X position (-1 = from the file's metadata) |
| `scy_ch` | integer | `-1` |  | mirror source: the channel holding the Y position (-1 = from the file's metadata) |
| `signal_ch` | array of integer | `[]` |  | signal channel indices to reconstruct (image: one output channel each; a single int is also accepted; empty = all non-galvo). Event output emits every channel regardless. |
| `source` | string | `"auto"` | `auto`, `mirror`, `pattern` | where the positions come from: mirror = the recorded galvo channels (each sample lands where the mirrors were), pattern = the stored scan-line pattern, auto = mirror when the galvo channels were recorded, else pattern |
| `split_roi` | boolean | `true` |  | reconstruct each scan pattern/region into its own image (one child item per pattern) vs one merged image |
<!-- parameters:end ScanReconstruct -->

<!-- speed:begin ScanReconstruct -->
## Speed and threads

**Uses every compute thread** — the samples (or photons) are placed on the grid by every thread.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end ScanReconstruct -->

## Design & implementation

*(v1.0.0 — first manual pass; the op predates it; 1.4.2 increment 129; 1.4.3 Stage 4
increment 139, 2026-10-25 — max / min keep a negative sample; 1.5.0 Stage 4 increment
149c, 2026-11-07 — a cell no sample reached is missing, not 0)*

- **1.5.0 (149c, the quality-mask plan's G — Kai's ruling of 2026-11-02): a cell no
  sample of the frame reached is missing (NaN).** Both paths — the galvo image
  (`scan_image.cpp`: `deposit_samples_into` marks its whole target missing first, a
  sample sets its cell's first value and adds after, `add_measured`) and the
  reconstruction core (`scan_reconstruct.cpp`: the image NaN-filled, the same
  deposit; the kymograph's points a shorter frame did not reach missing too). A raw
  sample that is itself missing is left out of sum / mean / splat (max / min did
  since 1.4.3); a cell whose every sample is missing is missing. Scatter counts
  photons into the zeroed array: inside the scan's footprint (the cells the beam
  visited or its photons reached, any frame) a 0 count stays 0, the cells outside it
  are written missing (one pass after the deposit). `ScanReconStats`
  gains `cells_outside`, `cell_frames_missed`, `cells`, `frames`
  (`count_missing_cells`), and the note the counts (one frame: "N of M cells got no
  sample"). The consumers all leave a missing sample out since 149b–149b4, so
  nothing downstream breaks (measured on DF0163's reconstruction: PSDiffusion2D,
  the matched Eventfinder2D, PSLocalisation and PeakDetect identical; the template
  Eventfinder2D 18 → 12 events, its null control 10 → 4; dF_R's noise law fitted
  over the real intensities 131–140 instead of 0–139). PSDiffusion2D's own rule
  (4.6.0: a 0 on a bright pixel is a missed cell) and PSLocalisation's 0-as-missing
  stay for reconstructions saved before 1.5.0 — on DF0086's saved reconstruction the
  rule caught the 111 corner cells but not the ~48 cells a frame the spiral missed,
  which entered the fits as zeros (D_iso 128 → 86, D_glob 172 → 154 with every 0
  missing). A splat weight of exactly 0 reaches no cell (a sample on a cell's centre,
  or at the grid's low edge — the pattern path's origin is a sample's own value —
  gave its empty neighbours a measured 0: 4 of DF0163's 66 corner cells, found by the
  review). The scatter footprint is the beam's and its photons' (a dark sample
  emits no photon, and "dark" is not "not measured"), marked by the workers as they
  deposit, one sequential pass after: +6–16 % on a scatter movie, nothing on the
  others. The dialog's preview sums the measured values (one NaN blanked a pixel). `ScanReconstruct.ACellNoSampleReachedIsMissingAndAMissingSampleIsLeftOut`;
  the existing tests of both paths read the rule.

- **1.4.3 (139): `max` and `min` no longer take 0 as a cell's "unset"** — they
  test the cell's sample count, and skip a NaN sample (as `max` did by accident) —
  on both paths, the galvo image (`scan_image.cpp`) and the reconstruction core.
  Under `max` a cell whose samples were all negative read 0; under `min` a sample
  of exactly 0 was replaced by the next one. `ScanReconstruct.MaxAndMinKeepANegativeSample`. A cell no sample reached in a
  frame still read 0 in every aggregation until 1.5.0 (above). On Kai's DF0163 reconstruction the
  corners outside the spiral pulled a whole-image trace from ~130 to ~100 and read as
  dark pixels to a noise estimate.

- Irreversible.
- Data types: **ND**, and **SPC** with a scan-line geometry (photon-native,
  the decay axis kept).
- A **composite** Femtonics scan (several patterns in one acquisition) is
  split into one child per pattern (`split_roi`, on by default): the time
  blocks are cut where the LineSeq channel changes when its runs match the
  number of patterns, and otherwise at steps in intensity or centroid. With
  `split_roi: false` one merged image is made.
- ★ This op is also the prior art for the SPC→scatter position join (G7 in
  `docs/FIMAS_Scatter_Op_Coverage.md` §4c): the same mirror channels that make an
  image here are what give a random-access photon its true (x, y).

## The three data kinds *(as built, §3.5 pass 2026-08-29)*

- ND input: mirror/pattern metadata drives the reconstruction; output
  is a dense image (grid_max RAM guard) or a synthetic photon table
  (`output: "event"`).
- SPC input: photon-native — each photon is remapped through the scan
  geometry (or a measured `.fmap` ScanMap via `apply_map`) and the
  decay axis is preserved (test_scan_reconstruct_spc).
- Scatter: not a scan source — no position-channel/pattern metadata.
  Stated refusal.

Composite multi-pattern Femtonics scans: `split_roi` gives one child
per pattern; the metadata-driven pattern split needs labelled real data
and stays a §3.13 row.

**Batch:** start from `{}` (source auto); the Help panel documents all
25 parameters. `scx_ch` / `scy_ch` of `-1` — their default — mean "the channels
the file's metadata names", given or not (1.3.1, increment 71: given as -1, as
the Batch window does, they were taken for channel numbers and a galvo scan
that reconstructs with no parameters stopped with "needs valid scx/scy
channels").

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
