# Line profile (LineProfile)

**What it does.** Reads out the image values along a straight line — or a
multi-segment line you bend around corners (a polyline) — and returns them as a
1-D profile (value vs distance along the line). You can give the line a width,
and it averages across that width perpendicular to the line for a smoother, less
noisy profile. With a bent line, the segments are joined into one continuous
profile and the distance axis runs along the whole path.

**When to use it.** Measuring an edge, a structure's cross-section, or intensity
along a feature; tracing a curved structure with a few corner points; on FLIM
data it gives a decay at each point along the line.

## At a glance

**What it is for.** *What it does* above gives it in full: the values along a
straight or bent line as a profile against distance in µm, averaged across a
strip of a chosen half-width. It takes dense images and photon data; a point
table is profiled on its binned view.

**When to use it — and when not.** *When to use it* above gives the cases. For
the mean against distance from a point, in rings around it, use `RadialProf`.
The item needs an X and a Y axis. A line shorter than half a pixel is refused;
that reason is given in the progress message ("the line is shorter than half a
pixel") and on the console ("Polyline too short."), not as the standard refusal.

**Choosing the parameters.** The line is `points` (two or more `[x, y]` vertices
in pixel coordinates), or `x0`, `y0`, `x1`, `y1` for a two-point line; in the
dialog it is the selected ROI. Choose `hw` from the feature: `0` reads the line
itself, and a larger value reduces noise when the feature is wider than one
pixel. Set `units` to `physical` when the pixels are not square, so that the
strip has its width in µm. For each of `z`, `frame` and `channel` choose `keep`,
`sum` or an index; `frame: keep` on a time series gives a distance × T
kymograph. The dialog starts at a half-width of 0.5 µm; a batch step that gives
neither `hw` nor `units` uses 1 pixel. The rest are in the *Parameter reference*
below.

**What you get, and how to read it.** *Output* below describes the two items,
`<name>_lineprofile` and `<name>_lineprofile_stats`. The note gives the number
of samples, the path length and step in µm, the half-width, and the peak, FWHM
and 10–90 % edge (for a point table these are in `_stats` only); with several kept slices these are of the first slice only,
and every slice is in `_stats`. The FWHM is taken about the highest point, half
way between the profile's minimum and maximum, so it is a width above the
profile's own minimum and not above zero. It reads NaN on a flat profile; where
a flank never falls below half way, that bound is the profile's end, so the
FWHM is a lower limit. A sample whose whole strip lies off the image is NaN.
For photon data the measurements are of the photon count per distance bin.

## In detail

**Output.** A profile along the line (× the kept axes), with the distance axis calibrated in
real length units (µm) — exact on a bent line and when the pixels aren't
square (different X and Y spacing) — with a decay per point for FLIM data.
For photon-counting (TCSPC/SPC) data the result stays photon-based — the photons
are kept and re-positioned along the line, so the per-photon timing is preserved
for further analysis rather than being flattened into an image. Beside it, a
small **`_stats`** item holds the measurements the dialog shows — the peak's
position and value, the FWHM and its two bounds, the 10–90 % rise of the
leading flank, the minimum and maximum — one row per kept slice, so on a
kymograph the FWHM against time is already there for a batch step.

**Live readout.** The dialog is a live profile tool: pick a ROI and the trace
plot fills in immediately, then tracks the ROI as you drag it and follows the
active 2-D panel as you scrub frames or change the display. Apply saves the
current profile as a new data item; the dialog stays open so you can keep
measuring (move the ROI, pick another, apply again).

**The panel must show the x–y picture, and the line be drawn on it** (0.2.172). The
line is a path across the image. With the panel set to another picture of the item
(x against T, x against z) the dialog says so and Apply makes nothing until the
panel's axes are x and y again; a line drawn on such a picture is not offered (a
greyed row at the end of the list counts such ROIs). Until 0.2.172 a line drawn on the x–T strip was profiled on
the image at the same numbers, the frame read as y.

**Dialog parameters.**

- **ROI** — a list of the image's ROIs; the profile runs along the selected one.
  Any ROI works: a line or polyline is followed end-to-end; an area ROI
  (rectangle, circle, ellipse, polygon, freehand) is profiled along its outline.
  This selection is independent of the ROI Manager — picking here doesn't change
  what's selected there. The chosen ROI is highlighted on the image so you can
  see which line you're reading. The **Draw ROI** icons under the list (line,
  polyline, rectangle, square, circle, ellipse, polygon, freehand) draw a fresh
  ROI straight onto the image; it's auto-selected when you finish.
- **Half-width** — a slider + value box for how far to average perpendicular to
  the line (0 = the line itself; larger = a smoother, wider band).
- **Units** — half-width in **µm** (the dialog's default, at 0.5 µm) or
  **pixels**: the **µm | px** switch on the right of the dialog's header
  (0.2.188) sets the `units` parameter and converts the half-width; a recorded
  step in pixels opens with the switch at px. A batch step that gives neither `hw` nor `units` uses the
  operation's own defaults instead: 1 pixel. The distance axis is always in µm.
- **Axes** — for each extra axis the data has (Z, frames/T, channel) a
  **keep / sum / pick** choice. *Keep* (default) carries it through to the result
  as its own axis — so on a time series, Apply produces a distance×time
  **kymograph**; *sum* collapses it; *pick* takes one index. The 1-D preview
  always shows the frame currently on screen.
- **Kymograph** (button, off by default) — toggles a live distance×time (or
  distance×Z) heatmap below the trace, for the kept axis. ND data only; for
  photon data the kymograph is produced on Apply and viewed in the main window.

**Measurements.** The plot marks the peak and shades the FWHM band, and the
readout — the **Result** box beside the half-width, above the button row
*(0.2.175; it was a line at the bottom of the dialog, the buttons under it)* —
gives the ROI's points and half-width, the peak value and position, the FWHM and
the 10–90% edge rise (all in µm) — handy for feature widths, resolution, and
edge sharpness. With no ROI to profile it says why.

**Trace controls.** The buttons beside the plot are the standard set — hold a
trace to overlay the next one for comparison (each held trace's label records
the half-width it used), normalise, and export the curve(s) to CSV/text or a
figure.

**Tips.** Increase the half-width to reduce noise when the feature is wider than
one pixel. Draw a polyline to follow a structure that isn't straight. Parts of
the line that fall outside the image come back blank. If the plot says the
active panel isn't showing this item, focus the panel that is displaying it.

<!-- examples:begin LineProfile -->
## Worked examples on the template data kit: LineProfile

No worked example on the kit yet.

<!-- examples:end LineProfile -->










<!-- parameters:begin LineProfile -->
## Parameter reference: LineProfile 1.5.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `channel` | any | `"keep"` |  | Channel axis: "keep" \| "sum" \| integer index |
| `frame` | any | `"keep"` |  | Frame/T axis: "keep" (→ kymograph) \| "sum" \| integer index |
| `hw` | number | `1.0` |  | Strip half-width, in 'units' (pixels or µm); 0 = the line itself |
| `points` | array of array | none |  | Polyline vertices [[x,y],...] (pixel). Overrides x0..y1 when given. |
| `units` | string | `"pixel"` | `pixel`, `physical` | Half-width units: pixel (default) or physical (µm) |
| `x0` | number | `0.0` |  | Line start X (pixel) — used if no points[] |
| `x1` | number | `10.0` |  | Line end X (pixel) — used if no points[] |
| `y0` | number | `0.0` |  | Line start Y (line) — used if no points[] |
| `y1` | number | `10.0` |  | Line end Y (line) — used if no points[] |
| `z` | any | `"keep"` |  | Z axis: "keep" (output axis) \| "sum" \| integer index to pin |
<!-- parameters:end LineProfile -->

<!-- speed:begin LineProfile -->
## Speed and threads

**Runs on one core** — the strip along the line is sampled on one core. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end LineProfile -->

## Design & implementation

*(0.9.109 (160e, the review of 160d; the operation unchanged): re-opened on a profile, another item picked in the Data item row takes the dialog to that item in compute mode - the profile is left as it is. Until then the dialog stayed on the profile with the new item as input, and *Apply — update tree* wrote the new item's profile into it, with no question (the form held the profile's restored settings); 0.9.110 (160f, the review of 160e; the operation unchanged): the window's title names the item picked in the Data item row (it named the item left); 0.9.111 (160g, the review of 160f; the operation unchanged): re-opened on a result, a setting its step leaves out is the operation's default - `hw` 1, `units` pixel, every axis kept - where the form kept its own (on the launcher's fresh re-open the dialog's 0.5 µm against the operation's 1 pixel, and *Apply — update tree* rewrote the profile with no question); a step with no polyline and other end points than the defaults (`x0`, `y0`, `x1`, `y1`) re-opens "Not fully restored" (the dialog profiles along a line ROI only), one with the default line re-opens with no ROI picked; hardened 2026-06-05; fine pass — polyline + calibrated axis 2026-06-08; re-pass — physical hw + anisotropic distance 2026-06-16; event-native SPC output v1.3.0; nD keep/sum/pick v1.4.0 2026-06-16; **§3.6 increment 42, v1.5.0, 2026-09-24 — the geometry shared with the viewer (`math/line_profile.h`), a uniform physical sampling step that makes the axis exact on a bent line, the `_stats` companion, help text, progress + cancel, the SPC frame counter split into (T, Z)**; 1.5.1 (149b) — a bilinear tap with a missing corner (NaN) reads the measured corners, their weights renormalised (`lineprof::bilinear_measured`, shared with the viewer's kymograph; a NaN corner made the tap NaN even at weight 0, so the profile lost its samples along a band's edge); a bin with nothing measured over the strip and the summed slices is missing; the intensity profile sums the measured bins)*

**Increment 42 (v1.5.0) — what changed and why.** The 42 survey measured the
distance axis on an L-shaped line (0,0)→(10,0)→(10,10) on 0.1 × 0.3 µm pixels:
the corner, physically at 1.0 µm, was labelled **2.0 µm** — every sample of the
first leg 2× too far along the axis, of the second 1.5× too short. 1.4.0
sampled each segment at ≈1 px and then labelled all samples with ONE average
step (total length / (n − 1)); on square pixels with non-integer legs the same
mechanism gave 4–10 % scale errors per leg. The geometry now lives in
`core/include/fimas/math/line_profile.h` (`lineprof::build_path`): the path is
walked in *physical* arc length at a uniform step Δ = min(dx, dy) — one sample
per finest pixel — so the uniform axis is exact by construction; each sample
carries its segment's perpendicular basis for the strip. The viewer's live
readout and kymograph preview call the same function (they had their own copy
of the old geometry, with the same defect), so the trace on screen and the
saved profile put every sample in the same place. The SPC path finds each
photon's nearest point in the half-width's own metric (µm through dx, dy when
physical) and bins it by physical arc — SPC and ND agree sample for sample on
a bent line (tested) — and splits the photon frame counter with
`spc_split_frame`, so a picked or kept frame is the T part and a kept Z is
re-encoded the same way. The measurements (`lineprof::profile_stats`) moved to
the core too: the op writes them into `<name>_lineprofile_stats` (the kept
axes × PARAMETER{peak_x_um, peak_v, fwhm_um, fwhm_lo_um, fwhm_hi_um,
edge1090_um, vmin, vmax}; for SPC over the photon count per distance bin) and
into the result note; `help_text()` for the batch processor; a progress
reporter with cancellation (a cancelled run leaves no item). A result made by
1.4.0 (one output) re-opened and Applied is saved beside as a fresh two-item
set, since the output count changed.

**nD generalisation (v1.4.0).** The op now collapses *only* the two in-plane axes
(X,Y) into the distance axis and, by default, **keeps every other axis**. Each of
Z / frame(T) / channel takes a `keep | sum | <index>` choice (`z`/`frame`/
`channel` params, default `keep`): Keep makes it an output axis, Sum collapses it
by summation, Pick (an integer, or legacy `-1`=sum) pins/merges one index. TCSPC
stays innermost. So a line on XYZT → `distance×Z×T`, on a FLIM series →
`distance×T×TCSPC` (a kymograph) — an ordinary nD item the viewer navigates;
display is not the op's job. Output axis descriptors are copied from the input so
calibration carries over. SPC follows the same rule event-natively: Keep frame →
the photons retain their frame and the result gains the TEMPORAL axis (a
photon-native kymograph); Z is the Z part of the photon frame counter
(`spc_split_frame`) and takes keep / sum / pick too.

**Purpose.** Extract an intensity (or decay) profile along a line **or
multi-segment polyline**, averaged over a perpendicular strip of half-width
`hw`.

**Inputs / outputs.** Input: a 2-D image (ND or SPC), optionally with a TCSPC
decay axis. **Type is maintained**: an ND input yields a `RESULT_ND` (distance × the kept axes) over a
SPATIAL_FAST distance axis (calibrated in µm); an **SPC input yields a new
`SPCEventTable`** over that same distance axis (event-native — see below). If the
source has TCSPC, the result keeps the decay axis (an ND per-point decay trace,
or the SPC photons' preserved micro-times).

**Algorithm.** `lineprof::build_path()` (v1.5.0; `math/line_profile.h`)
walks the polyline in physical arc length at a uniform step Δ = min(dx, dy),
producing sample centres with their physical position and the **local
segment's** perpendicular basis; zero-length segments are skipped. ND: at each
sample, M ≈ 2·hw·|B| + 1 bilinear taps across perpendicular offsets
`[−hw, +hw]` are averaged (ImageJ-style line profile with width); the
per-segment perpendicular means corners do not leak along-line. **SPC
(event-native, v1.3.0):** each photon's nearest point on the path is found in
the half-width's metric and, if within `hw`, the photon is **re-emitted into a
new `SPCEventTable`** with its position set to the bin of its physical arc
(`round(arc / step)`, step = total / (n − 1) ≈ Δ) and its `micro_time` / `macro_time` carried through — the
photon list is never densified to a grid (the event-data hard rule). The same Δ
on both paths is what makes an SPC bin and an ND sample the same place.

**MATLAB delta + improvement.** Now matches the MATLAB `data_showlineprofile`
`impolyline` semantics: a multi-vertex ROI yields **one continuous profile**
whose distance axis is the concatenated arc length (previously only a single
2-point segment was supported — the first fine-pass gap). The ND sampler remains
**sub-pixel bilinear** at perpendicular offsets (the 2026-06-05 rewrite, vs the
original bounding-box average). The 2026-06-16 re-pass closes the two items the
first pass left open:

- **Anisotropic distance axis.** Each segment's physical length is
  `hypot(Δx·dx, Δy·dy)` and the SPATIAL_FAST step is `total_phys / (n−1)` µm, so
  a diagonal line on non-square pixels reads its true length. (Until 1.5.0 the
  sample *density* stayed pixel-parametrised per segment, which made a single
  uniform step exact only for a straight line or an isotropic polyline — see
  increment 42 above; the samples are now placed at the uniform physical step.)
- **Physical half-width.** `units: physical` interprets `hw` in µm (the unit the
  MATLAB dialog asked for) instead of pixels. The perpendicular strip is built
  in the chosen space — each sample carries a perpendicular *basis* giving the
  pixel displacement per half-width unit (`(−uy, ux)` for pixels; the µm
  perpendicular divided by `dx,dy` for physical), so a µm band covers the
  physically-correct width even when `dx≠dy`. SPC measures the event–line
  distance in the same units.

Output wiring now uses `finish_op_multi()` (the SPC path the same by hand), so the result's `datainfo` calibration is
synced from the **output** dims (the distance step), not left at the input pixel
size. Off-image sample points are NaN.

**Parameters.** `points` = `[[x,y],…]` polyline vertices (pixels; ≥2; overrides
the 2-point form when present); or the 2-point fallback `x0,y0,x1,y1`; `hw`
(strip half-width, in `units`); `units` = `pixel` (default) | `physical` (hw in
µm); `z` / `frame` / `channel` each = `"keep"` (default → output axis) |
`"sum"` | integer index (legacy `-1` = sum).

**Batch contract.** `paramSchema()` lists all read params with defaults;
`describe_params()` summarises e.g. `polyline 3 pts, len=20px hw=1px z=keep frame=#0 ch=#0`
or `(0,5)->(10,5) hw=0.5um z=keep frame=sum ch=#0`.

**Edge cases.** Total polyline length < 0.5 px → rejected (the reason goes to
the reporter's message and stderr, not through `op_fail`). Zero-length interior
segments are skipped. Sample centre outside the image → NaN. `hw = 0` → a single
bilinear sample per point (the line itself); a negative `hw` reads as 0.
Uncalibrated dims (`dx=dy=1`) make `physical` numerically equal to `pixel` and
the sampling step one pixel.

**Closed in 42.** The "anisotropic polyline is exact only to a length-weighted
average" note that stood here understated a 2× scale error on a bent line's
legs; the uniform physical sampling step closes it without a non-uniform axis.

**GUI (live readout, 2026-06-16).** `LineProfileDialog` is now a live line-profile
tool. It drops the X0/Y0/X1/Y1 + frame/channel spinboxes and instead: (a) lists
the host's ROIs and profiles along the **selected** one — any ROI type, area
ROIs along their outline (circle/ellipse sampled, polygon/rect closed, mask =
bounding box) — its own selection independent of the ROI Manager; (b) a
half-width **slider + value box** with a **pixel/µm** toggle (drives the op's
`units`); (c) a `DecayPanel` + `TraceControls` (hold / normalise / export)
**preview** sampled from the active panel's on-screen plane, refreshing live as
the ROI is moved (`ImagePanel::roi_drag_preview`), redrawn/deleted
(`RoiPanel::rois_changed`), or the display changes (`ColumnWidget::view_changed`
/ `item_changed`) via a shared `OpDialogLiveBus`. Frame/channel come from the
active 2-D panel. Apply snapshots a result item and the dialog stays open
(`keep_open_after_apply`). The op is unchanged — the dialog feeds it `points[]`
+ `hw` + `units`; the on-screen plane reaches the dialog via
`OpDialogBase::ActivePlaneProvider`. The dialog re-targets the active item via
`ActiveItemProvider`. **Stage 2/3 (v1.4.0 GUI):** per-present-axis keep/sum/pick
combos (rebuilt on item change) drive the `z`/`frame`/`channel` params, so Apply
builds the nD result/kymograph; an optional **`KymographView`** (off by default,
toggled) plots distance×kept-axis using `OpDialogBase::colormap_fn`. The 1-D
preview and the per-frame kymograph columns share one `line_profile_sampled()`
geometry core.

**Tests.** `tests/core/test_lineprofile.cpp`: canApply; horizontal gradient
(bilinear values); perpendicular averaging leaves an x-only gradient unchanged;
diagonal sub-pixel bilinear; off-image samples → NaN; **polyline L-shape**
(continuous profile, joint de-dup, 21 samples); **distance-axis calibration**
(size + µm step); **anisotropic distance axis** (`dx≠dy` → hypot-weighted µm
step, not fast-axis-only); **physical half-width band width** (1 µm strip = 2 px
vs 1 px strip give different band means on a y-step image); **SPC event-native
bin by arc** (`SpcEventNativeBinByArc`: SPC in → SPC out, photons re-mapped to
arc bins, off-line photons dropped, micro-time preserved); **nD keep/sum/pick**
(`KeepFramesKymograph` → distance×T axis + per-frame values; `SumFrames` →
collapsed sum; `PickFrame` → one frame); **SPC kymograph** (`SpcKeepFramesKymograph`:
frame=keep → event table gains TEMPORAL, photons retain frame). Increment 42
added: **`BentLineAnisotropicAxisExact`** (the L on 0.1 × 0.3 µm pixels — every
sample's value is the physical position its label claims), **`BentLineNonIntegerLegs`**
(10.4 px + 3.6 px legs), **`SpcMatchesNdOnBentLine`** (photons on the L's
samples land in the ND bins), **`StatsOutput`** (a Gaussian bump → FWHM 2.355σ,
10–90 % rise 1.687σ, one row per kept frame, the note), `HelpTextAndVersion`,
`CancelLeavesNoItem`; `AnisotropicDistanceAxis` now asserts the length and the
per-sample positions (its 1.4.0 expectation had encoded the defect).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
