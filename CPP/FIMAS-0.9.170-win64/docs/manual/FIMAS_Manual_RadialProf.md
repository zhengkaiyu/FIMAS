# Radial profile (RadialProf)

**What it does.** Averages the image in concentric rings around a centre point and
reports the mean value as a function of distance from that centre — turning a 2-D
image into a 1-D "value vs distance" curve: the radial distribution of the signal
from a chosen point, inside any region. The distance is the straight line from the
centre, or — **geodesic** — the shortest path *inside the region*, so a signal
spreading along a curved dendrite or vessel is profiled along the structure, not
across it. For a Z stack it can instead average over concentric **spherical shells**
(3-D mode), for volumetric cells or 3-D point-spread functions. On a FLIM image it
keeps the decay (giving a decay, and hence lifetime/phasor, per radius); on photon
(SPC) data it stays photon-native.

**When to use it.** For anything where you care how a quantity is distributed with
distance from a point: a release site on a dendrite, a soma, a point-spread
function, a ring, a diffusion front. With **Error bars** on it also reports the
distribution's statistics — total, mean and rms distance, r50 / r90 — per frame,
so the spread of a signal against time is one Apply.

## At a glance

**What it is for.** *What it does* above gives it in full: the mean value in
concentric rings (in 3-D, shells) around an origin, against distance in µm. It
takes dense images and photon data; a point table is profiled on its binned
view.

**When to use it — and when not.** *When to use it* above gives the cases. For
the values along a drawn line, use `LineProfile`. The item needs an X and a Y
axis of more than one pixel each. When no pixel of the region lies at a finite
distance from the origin (a region off the image, a geodesic front that reaches
none of it) nothing is refused: the profile is one ring that reads NaN (on
photon data, an empty ring).

**Choosing the parameters.** `origin` sets how the centre is found: `center`
(the geometric centre), `max` for a spot or a point-spread function, or
`centroid`. A background pulls the centroid toward the region's centre; set
`val_lb` above the background, or give `origin_x` and `origin_y` (pixel
coordinates, fractions allowed). `dr` is the ring width in µm: smaller gives
finer radial detail and noisier rings. Set `metric: geodesic` when the signal
spreads along a curved structure, with `rois` drawn to follow it; `rois` also
ends the r axis at the farthest pixel of the region. `error: true` adds the
per-ring table and the distribution moments; then set `baseline` to `"median"`
when most of the region is background, or to the background level as a number
when the region is full of signal. The rest are in the *Parameter reference*
below.

**What you get, and how to read it.** *Output* below describes the profile,
`<name>_radprof`, and with `error` the companions `<name>_radprof_stats` and
`<name>_radprof_moments`. With `error` (since 1.8.0, increment 94) the profile
item itself carries its error: two columns, `mean` and `sem`, so the viewer
draws the band about the profile (the trace of a curve with columns; the
column to draw is chosen by name) and an ASCII export writes the two side by
side — a decay-per-ring profile and a photon profile cannot carry a column and
keep the companion only. The note gives the origin and how it was found, the
number and width of the rings, and the peak; with `error` it adds the baseline
and the first slice's total, ⟨r⟩, rms r, r50 and r90. Four readings go wrong.
Ring b is labelled at its centre, (b + ½)·`dr`; `r_mean` in `_stats` is the true
mean distance of the ring's pixels, and is the abscissa a fit against r needs.
For photon data the profile shown as intensity is the total photons per ring,
and outer rings cover more pixels; `mean_per_px` in `_stats` is the value per
pixel. A ring may hold very few pixels: check `count` and `coverage`. A
`baseline` above the true background biases the total, and the profile itself is
never baseline-subtracted. Uncalibrated data counts 1 µm per pixel.

## In detail

**Output.** A 1-D profile (value vs radius) in real length units (µm). A 3-D stack,
time series or FLIM input keeps its extra axes (e.g. a radius × frame map, or a
radius × decay FLIM profile); in 3-D mode the Z axis is folded into the radius. With
**Error bars** on, two companions are produced as well: a per-ring table (count,
mean, error, true mean distance, sum, ring coverage, cumulative fraction; the
error plane is named `sem` for images and `poisson_relerr` for photon data, not
`error` as the parameter table's description of `error` has it) and a
per-frame table of the distribution's moments (total above the baseline, ⟨r⟩,
√⟨r²⟩, r50, r90).

**The panel must show the x–y picture.** The dialog reads its origin, its region
and its rings off the plane the active panel shows, and radii are taken in x and
y. With the panel set to another picture of the item (x against T, x against z)
the dialog says so and Apply makes nothing until the panel's axes are x and y
again. (Until 0.2.161 it took the strip for the image: an origin of y = 19.5 on a
movie of 12 rows.) A centre picked while the panel shows another picture is not
taken, and the dialog says so (until 0.2.172 it became the origin once the panel was
back on x and y: a frame number for y). An ROI drawn on another picture is not
offered as the region.

**Dialog.** The dialog has an **embedded image** (the main viewer's plane; Z is set on the main viewer's Volume Navigator slab) next to the
live profile plot, and stays open after Apply so you can adjust and re-apply. You can
draw regions and pick the centre **either on the embedded image or on the main
viewer** — the two stay in sync.

- **Mode (2-D plane / 3-D volume)** — 2-D averages rings on the displayed plane; 3-D
  averages spherical shells over the Z stack (enabled only for data with a Z axis).
  In 3-D the main viewer's Z slab (Volume Navigator) sets the depth range of a
  region (with "Whole image" the whole stack is analysed), and its centre is the
  r=0 depth except for max / centroid, which Apply finds over the volume.
- **Region** — restrict the profile to an enclosed ROI, or choose "Whole image".
  You can draw a Rect / Ellipse / Polygon / Freehand straight from the dialog (on
  either image). The ROI also **limits the radius range** to its extent (so a tighter
  ROI zooms the profile onto a region instead of padding empty outer rings); in 3-D
  the ROI footprint plus the slab's depth range is the analysed sub-volume.
- **Centre (r = 0)** — choose the ROI/image **centre**, the brightest pixel
  (**max**), the intensity **centroid**, or press **Pick on image** and **click — and drag — on either image** to
  place the r=0 marker yourself. "Max" matches the old MATLAB default and is handy for
  point-spread functions and spots. In 3-D the depth of r=0 is the Z slab's centre for the centre and a picked point; max and centroid are found over the volume.
- **Ring dr** — the ring thickness (radial bin width) in µm; a slider + box. The
  radius is always in real units, so non-square pixels and an anisotropic Z spacing
  are handled correctly. Below a pixel the pixels are split into sub-samples so every
  ring stays populated.
- **Distance** — *straight-line* from the centre, or *geodesic*: the shortest path
  inside the region. In a curved structure two pixels at the same straight-line
  distance can be far apart along it; the straight-line rings then pool them (on a
  U-shaped tube they read 31–66 % low beyond the first bend — measured), the
  geodesic rings do not. Draw the region so it follows the structure; the r axis is
  then labelled "path".
- **Baseline** — the background level the distribution statistics subtract: none,
  the region's median (right when most of the region is background), or a value.
  A pixel below the baseline counts as nothing.
- **Plot** — what the trace shows per ring: the mean per pixel (the profile), the
  sum per ring, or the cumulative fraction of the signal enclosed by the ring's
  outer edge (r50 is where it crosses 0.5).
- **Show rings** — tints every other ring on the embedded image, clipped to the
  region and following the chosen distance; hovering a point of the trace lights its
  ring and the readout describes it under its table (distance, pixels, coverage, sum). With
  **Error bars** on the trace also shows the ± SEM band.
- **Z / frame / channel** — for stacks, time series or multi-channel data, each
  present axis can be **Kept** (becomes an output axis), **Summed**, or pinned to one
  index. In 3-D mode the Z control is greyed out (Z is consumed into the radius).
- **Error bars** — also output a per-ring count + spread companion (standard error
  for images; pixel count + Poisson error for photon data, which lets a photon
  profile be put on a per-pixel-mean footing).
- **Radial map** — show a 2-D heatmap of radius × a kept frame axis (or Z in 2-D
  mode), e.g. how the radial profile evolves over time or through a stack.
- **Value range** — not in the dialog: `val_lb` / `val_ub` are set in a batch
  step. No bound is applied unless one is given, so a signed map (ΔF/F, a
  difference image) keeps its negative pixels; the dialog's trace and its Apply
  use no bound, and a recorded bound is not restored.
- **The centre is used exactly.** A centroid, a ROI centre or a picked point is a
  real position (the X/Y boxes show two decimals; the result carries the full
  value) — the rings are not shifted to the nearest pixel.

**Tips.** Smaller **dr** gives finer radial detail but noisier rings; increase it to
average more pixels per ring. Use "max"/"centroid", or **Pick on image** and a click, to centre on a
bright feature. With an ROI the radius axis stops at the ROI, so draw a tighter ROI
to focus the profile. In 3-D, set the main viewer's Z slab to your cell's depth
range **before Apply** — the slab then fixes both the region's sub-volume and the origin
depth, and a full spherical profile is computed when you Apply (the live trace shows
the current 2-D slab as a quick proxy).

<!-- examples:begin RadialProf -->
## Worked examples on the template data kit: RadialProf

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f20_images.fimas`, item `radial_pattern`** (image scenes with a known answer: frames shifted by known amounts, a bleaching movie, a radial pattern, two lifetime populations, a cell under stripes)

```json
{"origin":"max","dr":0.1}
```

the radial profile about the brightest pixel: 1000 exp(-r / 0.5 um), ring by ring. It returns: the first value = 1000 (within 1); the number of rows = 32 (within 2).

<!-- examples:end RadialProf -->










<!-- parameters:begin RadialProf -->
## Parameter reference: RadialProf 1.8.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `baseline` | any | `0` |  | Baseline subtracted for the distribution statistics: a number, or "median" (the region's median) |
| `channel` | any | `"keep"` |  | Channel axis: "keep" \| "sum" \| integer index |
| `dr` | number | `1` |  | Ring/shell width in µm (radius is always physical, anisotropy-aware); below a pixel the pixels are sub-sampled |
| `error` | boolean | `false` |  | The profile with its error: the profile item gets a second column, sem (the ring's standard error of the mean; a decay-per-ring profile keeps its one column), drawn as a band about it; and the per-ring companion (count/mean/error/r_mean/sum/coverage/cum_frac) and the per-slice distribution moments (total/<r>/rms r/r50/r90) |
| `frame` | any | `"keep"` |  | Frame/T axis: "keep" (→ r×T map) \| "sum" \| integer index |
| `metric` | string | `"euclidean"` | `euclidean`, `geodesic` | euclidean = straight-line distance from the origin; geodesic = shortest path INSIDE the region (marching front) |
| `mode` | string | `"2d"` | `2d`, `3d` | 2d = rings (X,Y→r); 3d = spherical shells (X,Y,Z→r) |
| `origin` | string | `"center"` | `center`, `max`, `centroid` | Origin when origin_x/y/z not given |
| `origin_x` | number | `-1` |  | Explicit origin X (pixel coordinate, fractions allowed); <0 = use 'origin' mode |
| `origin_y` | number | `-1` |  | Explicit origin Y (pixel coordinate, fractions allowed); <0 = use 'origin' mode |
| `origin_z` | number | `-1` |  | Explicit origin Z (3d; plane coordinate, fractions allowed); <0 = use 'origin' mode |
| `rois` | array | none |  | Optional ROI index-set restriction (XY plane); also bounds the r axis to the ROI extent, and is the domain of the geodesic distance |
| `val_lb` | number | none |  | Lower value bound (exclude pixels below); absent = no bound |
| `val_ub` | number | none |  | Upper value bound (exclude pixels above); absent = no bound |
| `z` | any | `"keep"` |  | Z axis: "keep" (output axis) \| "sum" \| integer index to pin |
<!-- parameters:end RadialProf -->

<!-- speed:begin RadialProf -->
## Speed and threads

**Runs on one core** — the rings are summed on one core. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end RadialProf -->

**A missing sample** is left out *(1.8.1)*: over a summed frame, plane or channel axis a pixel joins its ring with the samples it has (one missing frame dropped it), a decay's sum leaves a missing bin out, and a region with nothing measured has no median baseline (missing, not 0).

## Design & implementation

*(0.9.111 (160g, the review of 160f; the operation unchanged): re-opened on a result, a setting its step leaves out is the operation's default - `dr` 1 µm, every axis kept - where the form kept its own (on the launcher's fresh re-open the dialog's 0.1 µm against the operation's 1, and *Apply — update tree* rewrote the profile with no question); a 2-D step with a region and no origin re-opens with a custom centre at the image's centre, (n − 1)/2, where the operation puts it (the form took the region's centre); a recorded `val_lb` / `val_ub` re-opens "Not fully restored" (the form has no field for them); bug-fixed 2026-06-05; origin modes + physical radius + ROI 2026-06-08; nD/FLIM + event-native SPC + ROI-bounded ring-centre axis v1.3.0; opt-in error companion + live GUI v1.4.0 2026-06-17; 3-D spherical shells + volume ROIs + embedded-preview GUI, units retired (radius always physical) v1.5.0 2026-06-27; §3.6 increment 43 — shared ring geometry, real-valued origin, bounds only when set, r_mean, help/progress/note, SPC (T, Z) split v1.6.0 2026-09-24; **43b — the geodesic metric (marching front), the distribution moments above a baseline, sub-pixel rings, the ring overlay v1.7.0 2026-09-24**; v1.8.1 (149b2): summed axes and decay sums leave a missing sample out; an empty median baseline NaN; **0.9.114 (162b, the review of 160g, H1 and M2; the operation unchanged)**: re-opened, `origin_x` / `origin_y` (and `origin_z` in 3-D) below 0 are "not given", as the operation reads them - the Batch window's −1 was a custom centre clamped to (0, 0) and the update rewrote the profile round the corner; an explicit origin is taken before `origin: max` / `centroid`; one coordinate alone is not a centre; a ring width outside the dialog's range on the item (on a small image, the operation's own 1 µm) and, in 3-D, a centre whose Z is not the main viewer's Z slab centre are "Not fully restored")*

**Purpose.** Radial profile: collapse the in-plane axes into a calibrated radius
axis and report the mean value vs r around an origin — for radially symmetric
structures, PSF / ring profiles, diffusion fronts. **2-D** (`mode:"2d"`, default)
collapses X,Y into rings; **3-D** (`mode:"3d"`) collapses X,Y,Z into **spherical
shells** for volumetric cells / 3-D PSFs, with the radius weighting each axis by
its physical step so an anisotropic Z is handled correctly.

**Inputs / outputs.** Input: a ≥2-D image **or** an SPC event table.
- **ND →** a `RESULT_ND` profile over a **`SPATIAL_FAST`** radius axis (size `nb`,
  step `dr`, **origin `0.5·dr`** so `r` is the ring CENTRE `(b+0.5)·dr`). The r
  axis replaces X,Y; every OTHER axis is **kept** by default — Z, frame(T) and
  channel each take `keep | sum | <index>` (the LineProfile `AxisSel` model) — and
  TCSPC stays innermost, so a FLIM image yields an **r × TCSPC** profile (the mean
  decay per ring → lifetime / phasor vs radius). Using `SPATIAL_FAST` (not GENERIC)
  frees the single inner slot for the decay.
- **SPC →** event-native: a new `SPCEventTable` over the r axis (photons re-binned
  by ring; micro/macro-time + frame/channel preserved) — SPC in → SPC out, never
  densified (the event-data hard rule). NB the
  displayed intensity is then the **total photons per ring** (the event-native
  quantity), not the per-pixel mean — use the `error` companion's count to rescale.
- **3-D (`mode:"3d"`) →** the same outputs over **spherical shells**: ND collapses
  X,Y,Z into the radius (each voxel `r = √((dx·Δx)² + (dy·Δy)² + (dz·Δz)²)`), keeps
  T/channel (Z is consumed), and preserves TCSPC innermost (r × decay for a FLIM
  volume); SPC decodes each photon's z from the linear frame (`z = frame % nZ`,
  `t = frame / nZ`) and re-bins into shells **event-native** (Z consumed, micro/
  macro-time + kept T/channel preserved). The `error` companion carries the
  per-shell voxel count. Meant for a real `SPATIAL_Z` axis (the dialog offers 3-D
  only then); the op does not check, and on one plane the shells are rings.
- **1.8.0 (increment 94):** with `error` the profile item is (r [× kept axes])
  × PARAMETER (`mean`, `sem`) — the profile and the companion's SEM in one
  item, `with_sem_column`; the FLIM profile (TCSPC is the inner axis) and the
  photon profile are unchanged. Kai, 2026-10-15: "Radial profile not saving
  the profile with error trace." Test `ErrorPutsTheSemBesideTheProfile`.
- **Opt-in `error` →** a 2nd output `*_radprof_stats` over (r, kept axes,
  `PARAMETER`): ND `{count, mean, sem, r_mean, sum, coverage, cum_frac}` (sample
  SEM of the per-pixel intensity); SPC `{count, mean_per_px, poisson_relerr,
  r_mean, sum, coverage, cum_frac}` — the contributing pixel count per ring lets
  the SPC total-per-ring profile be renormalised to a per-pixel mean — and a 3rd,
  `*_radprof_moments` (the GatedInt `error:true` pattern; ND via
  `finish_op_multi`, SPC via a 3-output node). `r_mean` is the **true mean radius** of the ring's pixels —
  the abscissa a fit against r wants: ring b's label `(b+½)·dr` overstates ring 1
  by 24 % and ring 2 by 7.5 % at dr = 1 px (measured, increment 43); below 1 % from
  ring 1 on at dr = 2.5 px.

**Algorithm.** Pick the origin (below). Each pixel's radius
`r = √((dx·(x−ox))² + (dy·(y−oy))²)` selects ring `⌊r/dr⌋`; pixels outside
`[val_lb, val_ub]` (only when a bound is given), NaN pixels, and (ROI active)
pixels outside the ROI are excluded; each ring reports the per-pixel mean (FLIM: the mean decay), empty →
NaN. A Sum/Pick axis is combined into the ring value but each in-ring pixel is
counted **once**. `dx,dy(,dz)` are the physical axis steps — the radius is **always
physical** (an uncalibrated axis falls back to 1 µm/px); the old pixel mode is
retired. **3-D** adds the `(dz·(z−oz))²` term and bins into spherical shells. Single
pass per output slab; `error` accumulates Σintensity² in the same pass (ND) or
per-(ring, slab) photon totals (SPC).

**Origin.** Explicit `origin_x/origin_y` (and `origin_z` in 3-D) take precedence —
they are **real positions** (pixel centre = integer; fractions allowed) since
v1.6.0, so a centroid or a fitted centre is used exactly (rounding it to a pixel
moved the inner ring means of a σ = 3 px spot by 5–10 %, measured); else the
`origin` mode: `center` (the geometric centre `(n−1)/2`, default — `n/2` until
1.5.0, half a pixel off on an even axis), `max` (intensity maximum — MATLAB
`op_RadialProf`'s "ALL" default), `centroid` (intensity-weighted).
`max`/`centroid` resolve over the in-bounds, in-ROI reference (pooled over
planes, frames and channels — in 3-D per voxel over the volume — for a stable
centre). In the GUI
the in-plane origin is also set by **clicking / dragging** on the image (below); the
dialog passes an explicit `origin_x/origin_y` (so the marker matches the result) and,
in 3-D, `origin_z` = the centre of the current Z slab (for `center`/custom; `max`/
`centroid` are left to the op to resolve over the whole volume).

**MATLAB delta + history.** The 2026-06-05 pass fixed the **profile-collapse bug**
(bins written to the absent x index). 2026-06-08 closed the gaps vs MATLAB
`calculate_rprofile` (physical `datainfo.X/Y` radius, intensity-max default):
`physical` (anisotropic) radius, `max`/`centroid` origin, **ROI restriction**
(`RoiContract` `OptionalRestrict` + `Reduce`). v1.3.0 generalised to nD/FLIM
(keep/sum/pick + decay-vs-radius), made the **SPC path event-native**, **bounded
the r axis by the ROI** extent (not the image corner), and moved the axis label to
the ring centre. v1.4.0 added the opt-in `error` companion and the live GUI. v1.5.0
added the **3-D spherical-shell** mode (ND + event-native SPC) over true volume ROIs
(the n-D ROI foundation), retired the pixel/units toggle (radius always physical), and
reworked the GUI around the reusable embedded image preview.

**§3.6 increment 43 (v1.6.0, 2026-09-24).** The survey of the dialog against the
op measured four disagreements and fixed each at its root: (1) the 2-D ring geometry,
the plane profile (mean / count / SEM / r_mean) and the origin search now live in
`math/radial_geometry.h` (`ring_bin2d`, `ring_count2d`, `ring_profile_plane`,
`origin_from_plane`, `centre_of`; since 43b both bin through `RingGeom` —
`ring_of`, `ring_count`, `ring_profile_geom` — and the first three are unused),
used by the op **and** the viewer's live trace —
which had its own copy — so the trace IS the result (max |trace − op| = 0 in the
offscreen harness); (2) `origin_x/y/z` are real-valued and the dialog passes the
exact resolved centre (it rounded to a pixel: 5–10 % on the inner rings); (3) the
value bounds apply **only when given** (the default `val_lb = 0` silently dropped
every negative pixel of a signed map — and the dialog's trace did not, so preview ≠
Apply); (4) `center` is `(n−1)/2`. Also: `r_mean` in the companion; `help_text` (one
heading per parameter); progress + cancellation (5-arg `execute`); a result note
(origin and how it was found, rings, region, peak — with the true mean radius when
the companion is on); the SPC 2-D path splits the photon frame counter into (T, Z)
with `spc_split_frame` and honours `z` keep/sum/pick (it read the raw counter).

**§3.6 increment 43b (v1.7.0, 2026-09-24) — the radial distribution from a chosen
point in an arbitrary region.** Kai's use: a known centre, an arbitrary (not
isotropic) ROI, the radial distribution histogram of the signal from that point — so
the spot-style readouts (peak, fit, FWHM) were dropped and four things added, each
measured first: (1) **`metric: geodesic`** — the shortest path inside the region
from the origin, by the new core tool `math/fast_marching.h` (the marching front:
N-D with physical spacing, mask-constrained, sub-voxel seeds started exactly within
two voxels, second-order upwind; vs the Euclidean distance on a full mask mean 0.2 %,
max 0.16 px; within 0.3 px of a 4×-finer reference on a bent tube; a wall-hugging
path along a curved boundary is ~2.5 % longer than the continuum because the pixel
mask's boundary lies at pixel centres — halves with each doubling of resolution).
On a U-shaped tube the Euclidean rings read −31…−66 % beyond the first bend; the
geodesic rings are within ±1 %. 2-D and 3-D, ND and SPC. The same marching front
is the seed of the future 3-D structure-reconstruction analyser (minimal paths,
centrelines, geodesic shells — `claude/marching-front-core-tool-note.md`).
(2) The **distribution statistics** above a `baseline`: the `_moments` output per
kept slice — total, ⟨r⟩, √⟨r²⟩ (a 2-D Gaussian gives √2·σ; ∝ √(4Dt) for a spreading
cloud), r50, r90 (from the cumulative at the ring EDGES — labelling it at the ring
centre read r50 0.2 px low) — and `cum_frac`, `sum`, `coverage` (the fraction of
the ring inside the region, straight-line metric) in `_stats`. The distribution is
of max(v − baseline, 0) per pixel: a signed sum made ⟨r⟩ negative and ⟨r²⟩
undefined on a decaying tube with the median baseline (found by the harness); the
clipped form keeps the moments positive-weighted and the cumulative monotone, at
the price of a positive bias when the baseline sits above the true background.
(3) **Sub-pixel rings**: below a pixel the pixels are split into sub-samples
(counts become areas); nearest-pixel binning left rings empty below ~0.7 px.
(4) The dialog: the metric / baseline / plot-quantity controls, the ring overlay on
the embedded image (every other ring, clipped to the region, following the
metric) with the hovered ring lit and described, the ± SEM band, the distribution
in the readout (since 0.2.175 the **Result** box beside the parameters, above the button row: a column for the
region — the centre, the rings, dr, the total, ⟨r⟩, rms r, r50, r90 — and under it how the rings were made;
it was a line at the bottom of the dialog, the buttons under it). The live trace equals Apply for the geodesic metric too (the
`gui43b` harness, 25 checks).

**Parameters.** `mode` (`2d`|`3d`, default `2d`), `dr` (µm — radius is **always
physical**; the old `units`/pixel toggle is retired; sub-sampled below a pixel),
`metric` (`euclidean`|`geodesic`), `origin`
(`center`|`max`|`centroid`), `origin_x`/`origin_y`/`origin_z` (explicit real
positions, −1 = use mode; `origin_z` 3-D only), `val_lb`/`val_ub` (absent = no
bound), `baseline` (a number, or `"median"`), `z`/`frame`/`channel`
(`keep`|`sum`|`<index>`; `z` is consumed into r in 3-D), `error` (bool — the
`_stats` and `_moments` companions), `rois`
(optional restriction — also **bounds the r axis** to the ROI extent and is the
geodesic domain; in 3-D the ROI's Z-extent `[z_lo,z_hi]` from the navigator slab
defines the analysed sub-volume, extruded from its X,Y footprint).

**Batch contract.** `paramSchema()` complete with defaults; `describe_params()`
e.g. `dr=0.5 um geodesic origin=(17.3,22.6) baseline=median z=keep frame=keep
ch=keep +err +ROI` (bounds / baseline shown only when set); `help_text()` documents every
parameter and the outputs.

**Edge cases.** `nb` = ⌊max r / dr⌋ + 1 is never below 1: a region with no pixel
at a finite distance gives one NaN ring, not a refusal (the bare "ND computation
failed." / "SPC computation failed." is left for an `nb` that overflows). `nb` is sized from the farthest CONTRIBUTING point — the farthest
in-ROI pixel when a region is set (the ROI bounds r), else the farthest image
corner — so there is no empty padding. No value bound is applied unless given
(MATLAB's default `val_lb = 0` was dropped in v1.6.0: it silently excluded the
negative pixels of signed maps). Each ring is labelled by its centre `(b+0.5)·dr`;
the true mean radius of its pixels is `r_mean` in the `error` companion. A
`max`/`centroid` origin that finds no qualifying pixel falls back to the centre and
says so in the note.

**Future (noted).** An angular (azimuthal) profile is a sibling operator if
wanted; a numeric `r_max` cap could complement ROI bounding; per-pixel clipping of
the SPC baseline (it clips at ring level) would need a per-slot count map.

**GUI (live, v1.5.0 2026-06-27).** `RadialProfDialog` is a live inspector
(`keep_open_after_apply`, the LineProfile pattern) with an **embedded image preview**
(`EmbeddedImageView`, fed the main viewer's plane by `set_plane`, its own slab slider hidden) beside
the `DecayPanel` r-profile trace. Controls: a **Mode** combo (2-D plane | 3-D volume,
enabled only when the item has a `SPATIAL_Z` axis); a **region** chooser ("Whole
image" or any enclosed ROI, + Rect/Ellipse/Polygon/Freehand draw buttons); the
**centre (r=0)** by preset (ROI/image centre, intensity max, centroid) or by
**clicking / dragging** the r=0 marker; a `dr` slider (µm); per-axis keep/sum/pick
(the Z row greys out in 3-D — it is consumed); an **Error bars** checkbox; and a
**Radial map** toggle (`KymographView`: r × a kept T axis — also Z in 2-D — ND-only;
the SPC map is the Apply result). **Both the embedded preview and the main viewer are
fully interactive**: draw buttons arm the tool on both, ROIs drawn on either are built
with the shared `RoiData::make_*` factories and routed through `RoiPanel`
(`OpDialogBase::roi_sink_` → `add_prepared_roi`) so they land in the item's ROI list
and render everywhere; centre picks on either route through
`OpDialogLiveBus::poke_center`. In **3-D** the main viewer's Volume Navigator slab
`[lo,hi]` at Apply is the region's Z-extent and its centre is `origin_z`; the embedded preview tints the
selected region (`ImagePanel::set_pixel_highlight`, the Phasor/Barycentric
coloured-mask mechanism) and the trace shows a 2-D slab proxy while the full
spherical profile is computed on Apply. Markers/tints clear and the pick tool disarms
on close.

**Tests.** `tests/core/test_radialprof.cpp`: canApply; profile recovers the
per-bin value (collapse-bug regression); value bounds; custom origin; origin=max
locks onto the peak; **anisotropic physical radius** (dx≠dy); ROI restricts **and
bounds** the domain; **FLIM mean-decay per ring**; **keep/sum/pick frames**;
**event-native SPC bin-by-ring**; **error companion** (ND SEM; SPC count/mean/
Poisson); **SPC ROI restriction + bounding**; **origin=max within a ROI**; **3-D
spherical shells**; **3-D anisotropic Z**; **3-D error companion**; **event-native
SPC 3-D shell bin**; increment 43: **negative values kept by default** (and an
explicit `val_lb` still excludes), **sub-pixel origin** (exact vs rounded),
**`center` = (n−1)/2**, **the centroid used exactly** (with the note and the
companion's count / r_mean), **SPC (T, Z) split + z pick / keep re-encoding**,
**SPC companion r_mean**, **help documents every parameter**, **cancel adds
nothing**; increment 43b: **the geodesic metric on an L-shaped region** (every ring
within 3 % of the along-path decay, the straight-line rings > 10 % off beyond the
bend; the axis labelled "path", the note), **sub-pixel rings stay populated**
(areas sum to the pixel count), **sum / coverage / cum_frac**, **the moments of a
Gaussian spread per frame** (√2·σ, 1.2533σ, r50, r90), **the median baseline
removes a background**, **SPC geodesic**. `tests/core/test_radial_geometry.cpp`
covers the 3-D helpers; `tests/core/test_fast_marching.cpp` the marching front
(Euclidean accuracy, anisotropy, 3-D, seeded nodes kept exact, a wall, unreached =
∞, a seed outside the mask, the L tube via the inner corner, a speed map, t_stop).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
