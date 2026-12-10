# BarycentricMap

Graphical unmixing: turn each pixel's measured coordinate into **fractions of N
components** you define by placing endmember vertices.

## At a glance

**What it is for.** BarycentricMap expresses each pixel as a mixture of
reference components. It reads where the pixel's coordinate falls relative to
the endmember vertices and returns one fraction per vertex. It works on dense
parameter maps (the `g` and `s` planes of a `Phasor` result) and on dense
multi-channel images.

**When to use it — and when not.** Use it after `Phasor` to turn positions on
the phasor plot into fractions of two or three species, or on a multi-channel
image for linear spectral unmixing. Photon data is transformed first: run
`Phasor`, then this on its result. The operation refuses an item with no dense
data, fewer than two vertices, a `channel` source with fewer than two channels
or with a TCSPC axis, and a vertex whose dimension differs from the coordinate
dimension.

**Choosing the parameters.** `vertices` decide every fraction. Take them from
pure references measured on the same instrument and settings, from points on
the universal semicircle for known lifetimes, or from the extremes of the
phasor cloud. Label them: the labels name the output planes. `coord_dims`
selects the coordinate: `[0,1]` is `g`, `s` of the first harmonic, and
`[0,1,6,7]` adds the second harmonic, which is needed to resolve more than
three components on phasor data. `coord_source` is `parameter` for a phasor
result and `channel` for spectral unmixing. `project_from` drops a component,
for example an additive background vertex, and renormalises the rest. The rest
are in the *Parameter reference* below.

**What you get, and how to read it.** One map in which the coordinate axis
is replaced by one fraction plane per vertex, named by the vertex labels
(`l1`, `l2`, … when unlabelled), each in [0, 1] and summing to 1. The note
states the endmembers by name with their coordinates and the planes they were
read against, how many pixels have fractions, how many of those lie outside
the endmembers' simplex (with two endmembers in a plane: beyond an end of
their segment), and the median distance from a pixel's coordinate to the
mixture it was given beside the endmembers' own span (with two endmembers:
how far the pixels sit off their line).
Three things go wrong. Fractions are always returned, also when the vertices
do not bracket the data: a pixel outside the simplex is given a mixture on its
edge, so read those two numbers in the note (see *Where it stops being
trustworthy* below). When half the pixels or more lie outside, or the median
distance is more than a quarter of the span, the note and the batch lane carry
a caution. When the note says NOT IDENTIFIABLE, the vertices cannot
determine the fractions (four endmembers on a single-harmonic phasor, or
collinear or duplicated vertices) and the reported values are arbitrary. NaN
marks a blank input pixel, or a coordinate that is not a mixture of these
components.

## In detail

The vertices are the calibrated reference frame, and the number of them decides
what the maths is:

- **2 vertices** — fraction along a line (the classic two-species phasor mix).
- **3 vertices** — triangle barycentric coordinates.
- **more than 3** — non-negative least squares unmixing.

Two coordinate sources:

- **parameter** (default when a PARAMETER axis exists) — the coordinate comes
  from the PARAMETER slots named by `coord_dims`. `[0,1]` is a phasor result's
  (g, s); `[0,1,6,7,…]` stacks multiple harmonics, which separates species that
  a single harmonic cannot.
- **channel** — the coordinate is the per-channel vector, i.e. classic linear
  spectral unmixing. Needs ≥2 channels and no TCSPC axis.

Every other axis (x, y, z, frame, and channel in the parameter case) is
preserved; only the coordinate axis is replaced by the fraction axis.

Pixels whose coordinate is NaN — blank or photon-starved upstream — stay NaN
rather than being unmixed into a meaningless fraction.

**A caution worth stating:** unmixing always returns fractions, whether or not
your vertices actually bracket the data. If a large share of pixels sits outside
the simplex you drew, the fractions are extrapolation, not measurement. Check
the cloud against the vertices before trusting the map: the result's note
counts the pixels outside, and the batch lane warns when they are half or more.

## Where it stops being trustworthy

Measured for the Stage 4 pass (156c, 2026-11-17). The twin: two species of
3.3 ns and 1.0 ns behind a 170 ps response on a 256-bin, 48.8 ps axis, the
share of the second set by the column, every pixel its own Poisson draw,
`Phasor`'s bare step, the endmembers the two pure columns of the noiseless
image. Error of the `fast` fraction (mean − truth) and its scatter (sd) over
200 pixels a share, at the default `sum_weight`:

| counts in a pixel | pure slow | share ¼ | share ½ | share ¾ | pure fast |
| --- | --- | --- | --- | --- | --- |
| 100 000 | +0.002, sd 0.002 | 0.000, sd 0.004 | 0.000, sd 0.005 | 0.000, sd 0.005 | −0.001, sd 0.002 |
| 20 000 | +0.004, sd 0.006 | +0.002, sd 0.010 | +0.001, sd 0.010 | −0.001, sd 0.010 | −0.003, sd 0.005 |
| 5 000 | +0.008, sd 0.012 | +0.001, sd 0.020 | +0.001, sd 0.020 | +0.002, sd 0.019 | −0.007, sd 0.012 |
| 1 000 | +0.019, sd 0.026 | +0.004, sd 0.045 | −0.001, sd 0.038 | +0.002, sd 0.042 | −0.018, sd 0.026 |
| 300 | +0.035, sd 0.051 | +0.006, sd 0.079 | +0.001, sd 0.079 | −0.003, sd 0.083 | −0.030, sd 0.044 |

- **Between the endmembers the fraction is unbiased**; its scatter is the
  counting noise (0.02 at 5 000 counts a pixel, 0.08 at 300).
- **A pure pixel reads short of pure.** A fraction cannot leave [0, 1], so
  the noise that would carry a pure pixel past its endmember is cut off, and
  the mean of pure pixels sits inside: 0.97 for 1 at 300 counts. Compare
  medians over a region, or bin first.
- **The fraction is a share of the photons `Phasor` summed**, not of all the
  photons and not of molecules. With `Phasor`'s bare step (the decay from its
  peak on) a pixel of half the photons from each species reads 0.482 for the
  short one; with the whole period (an assumed or measured response) it
  reads 0.503.
- **Endmembers measured on separate items** carry each item's own time zero.
  The twin's 1.0 ns species alone peaks a bin earlier than in the mixture
  image: its point moves by 0.0012 and the fractions by up to 0.002. Small,
  and gone when every item is transformed with the same response
  (`phase_ref`).
- **Endmembers typed from known lifetimes** belong on the locus of the
  `Phasor` result's own period and time zero, which its note states (9.77 ns
  from the peak on `cell1_-075um.sdt`, not the 12.5 ns of the axis). Points
  of the 12.5 ns semicircle for 4 ns and 1 ns put all 4 096 pixels of that
  cell outside the segment: the map is 1.000 everywhere, and now says so.
- **One population is not a mixture.** On `cell1_-075um.sdt` (SPC-830,
  block 0 binned 8 × 8) the cloud is 0.0043 wide along its long axis and
  0.0029 across. Endmembers at its 2nd and 98th percentile are 0.018 apart
  and the median pixel sits 0.0022 off their line: the fractions there are
  the cloud's noise spread over [0, 1], and they move by a mean of 0.06 (up
  to 0.32) between `sum_weight` 1 and 100. No caution fires there (203 of
  4 096 pixels beyond the ends; a median distance of an eighth of the span):
  the note's two numbers (median distance, span) are how to see it.
- **What "outside" counts.** A pixel given a fraction of exactly 0 while its
  coordinate is off its mixture by more than a millionth of the span. With
  three endmembers in a plane that is a pixel outside the triangle. With two
  it is a pixel beyond an end of the segment; every pixel off the line is
  also given a mixture ON the line, and how far off they sit is the median
  distance. With more endmembers than the coordinate can resolve the count is
  not made.

## Batch parameters

```json
{ "coord_source": "parameter", "coord_dims": [0, 1],
  "vertices": [ { "coord": [0.9, 0.3], "label": "free" },
                { "coord": [0.4, 0.5], "label": "bound" } ] }
```

The legacy `{ "g": …, "s": … }` vertex form is also parsed. The dialog copies
the vertices into the parameters when it invokes the op; on a phasor result it
stores them on the source item (`barycentric_vertices`, opened with them next
time; through a trial set, on each trial) when Apply makes or updates a map —
never on a close *(158)*. On an image of channels nothing is stored:
the item has no field for spectra (until 158 it held the first two numbers of
each as a (g, s), which nothing read). *Phasor*'s and
*NC-PCA*'s **Barycentric unmix →** hand their components to the dialog they
open; the item is written by that dialog's Apply.

`coord_source` left out (or `auto`) reads the PARAMETER axis when the item has
one and the channels otherwise. `rois` restricts the map to ROI shapes drawn
on the x-y image (NaN outside; the note's counts are then the region's). In
the dialog it is the row picked in **Region (source)** *(158b; until then the
Region list picked what was highlighted, not what was computed, and only a
macro or the Batch window set `rois`)*.

**Two pictures, two sets of regions, one cursor** *(158b — the design of Exp
Fit and NTC, on this dialog)*. On the right, above: **the source's picture** —
the intensity of the image the coordinates were made from, on the plane
shown. For a phasor map that is the image *Phasor* read (each pixel's decay
summed, of the channel shown; photons counted on photon data, those whose
micro time is on the decay axis, as the map counts them *(0.9.129)*); an image of
channels — RGB, several detectors — is its own source, its channels summed.
When the session holds no such image on the map's grid (a phasor map loaded
without it), the pane says so. Its draw tools make regions of **the item
being unmixed**, and its list, **Region (source)**, holds *Whole image* and
that item's ROIs. **The row picked there is the step's region**: a ROI
restricts the map to its pixels (no value outside — the preview shows that;
where the solve is slow, four endmembers and more on a large image, the
preview takes every n-th pixel and the region's edge is right to that
spacing only), *Whole image* writes no `rois`. A ROI becomes the pick by a
click on its row, by being drawn on the source picture, or by being selected
in the ROI Manager. Below: **the map** — the selected
component's fractions (**Map of:**), live — with **Region (map)**, the map's
own regions, drawn on the map. A map region never changes the step; picked,
its pixels are marked in the two plots. The regions drawn on the live map go
with the result Apply makes (as copies; a re-opened result's are its own).
**The picked region** — the last pick in either list — has its pixels marked
in the (g, s) cloud and in fraction space, in its outline's colour.
**The cursor** is the main viewer's: it is drawn on both pictures, a click on
either moves it (on whichever panel shows the item, the image it was made
from, the result being re-edited, or a result this dialog's Apply made), and
its pixel is marked in both plots whenever it is on one of those *(until
158b: only with a "Cursor pixel" row selected; that row is gone)*. A
region drawn in parameter space (the fraction or the (g, s) plot) tints its
pixels on both pictures and on the main viewer's image.

**The layout** *(0.9.113, 162; Kai, 2026-11-21: "The UI now has a large empty space top right: move the
fraction-space part there")*. The top row holds the components table, Calibration and, right of them, **Fraction
space (Cₙ)** — its tool buttons, the Parameter ROIs list beside its plot, and the plot's density and LUT row. Below
the action row (*Copy parameters* … *Apply*), the (g, s) plot and the two pictures share the dialog's width (until
0.9.113 the fraction space stood between them, and on a laptop screen the dialog scrolled both ways).
*(0.9.114, 162b; Kai, 2026-11-22: a dialog opens at about 80 % of the screen's width and 70–80 % of its height, and of
a large screen "maximise it but keep the image plots as square as possible and the phasor semicircle as rectangular as
possible")*: the dialog opens at 80 % of the screen's width and up to 90 % of its height where its plots can use it;
the fraction space's plot needs 170 px, not 240, and its density histogram is a strip, so it no longer sets the top
row's height; the two pictures are no wider than square (their region column beside them) and the (g, s) plot no
wider than its semicircle's 2.2 : 1 and its axes; a third of a tall window's spare height goes to the fraction space.
Measured at the viewer's 12 pt: on a laptop at 150 % (1707 × 1067) the (g, s) plot and the source picture are whole
as the dialog opens and the map 93 % (76 %, 100 % and 33 % at 0.9.113; on a 1080p screen it scrolls more); on a
1440p at 125 % (2048 × 1152) it opens 1626 × 1104 in its scroll area, the content 1208 px tall — 104 px to scroll
(0.9.114 said "everything is whole": the review of 162b, measured on the kit's phasor result); on a 1440p at 100 %
or a 4K at 150 % it opens 2035 × 1253, no scrolling. **Not closed**: the widths the plot and the pictures are held
to follow the window's history — at one size the (g, s) plot can be 1 071 to 1 280 px wide by the way the window got
there (its height depends on those widths through the layout); the shapes keep within the rule.

**Channel** *(158b)*. A phasor map of several detectors has a channel axis and
the step unmixes every channel. The **Channel** row under the plot picks the
one whose cloud, map and source picture are shown (until 158b: channel 0
alone, with no way to another). With **Link T/Z** on it follows the main
viewer's channel.

**The dialog's preview is the map, live — in every form.** The fraction image
is the operation's own solve of the plane shown, and the fraction-space plot
places each pixel by that solve (three endmembers on a phasor, none dropped:
at the pixel's exact barycentric position, outside the triangle where the
pixel lies outside it — the map gives it the nearest mixture). Both are re-done
whenever anything the step holds changes (a handle dragged, a value
typed in the components table, a component unticked, **Drop them**, the plane),
at the step's `sum_weight` and `normalise`, against the endmembers as the step
holds them (twelve digits), with the operation's rule for a missing value (no
value). So there is no **Calculate**: the dialog has **Apply**, **Apply — new**
and **Close** *(158; Cancel until 0.9.118)*. Opened on a map it made (re-edit), **Apply — update tree**
recomputes that map in place and **Apply — new** saves another beside it; the
dialog then re-edits the NEW map, so a further *Apply — update tree* changes
that one and leaves the first as it was *(0.9.108. In 0.9.107 alone the dialog
went back to the first map after an Apply — new, and the next "Apply — update
tree" replaced it — the map Apply — new had been pressed to keep; before
0.9.107 that press made yet another new item.)* On a phasor result the endmembers are the handles; on a
multi-channel image, the channels themselves (the direct form: unit
endmembers) or the endmember spectra added from regions.

**One plane at a time.** The map is unmixed plane by plane, and the frame and Z
rows show one plane: drag the band (or type the plane) to sample through them.
A widening (the wheel, an edge, right-click) is not taken — a preview of a
window of planes pooled them into a picture the map does not hold *(until 158;
its intensity-weighting toggle went with it)*.

⚠ **The direct form on raw counts.** The step's Σ=1 row at `sum_weight` 1
competes with coordinates of the counts' size, so on raw counts the map — and
now the preview, which is the map — is not each channel's share of the pixel's
sum: the row takes the same amount off every channel and clips the smallest.
How far that goes depends on the data: on three windows of an SPC-830 decay a
third of the values are 0 or 1 (one channel a pixel clipped); on two
detectors' counts every pixel is 0 or 1 on one file and the shares stretched
(0.42 – 0.55 for 0.46 – 0.53) on another. The same step with `sum_weight` 0
gives the shares (a macro or the Batch window; the form has no box for it).
Kai ruled on 2026-11-18: left as it is — `sum_weight` stays 1 for every form.

A re-opened step keeps what the form has no box for — its `sum_weight`, its
`normalise`: the line under the components table names them, the preview
follows them, Apply writes them, and **Drop them** returns to the form's own
step. Its region (`rois`) comes back as the row picked in **Region (source)**
when it is one of the item's ROIs *(158b)*; a region that is not (several
ROIs, or one deleted since) stays with the step — named on the same line, the
preview restricted by it, written by Apply — until a row is picked by hand. On a multi-channel
image a re-opened step of endmember spectra comes up as that. A step on other
planes than g and s of the first harmonic, or with another number of
coordinates per endmember than the form shows, cannot be shown: the form says
so and does not restore it — run such a step from the Batch window or a macro.
*Phasor*'s **Barycentric unmix →** opens the analyser on the phasor map with
its components; with nothing calculated it says to Calculate first.

<!-- examples:begin BarycentricMap -->
## Worked examples on the template data kit: BarycentricMap

No worked example on the kit yet.

<!-- examples:end BarycentricMap -->










<!-- parameters:begin BarycentricMap -->
## Parameter reference: BarycentricMap 1.3.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `coord_dims` | array | none |  | Source-axis indices that form the coordinate vector. Default [0,1] for a parameter source (g,s); all channels for a channel source. Use e.g. [0,1,6,7] for stacked multi-harmonic phasor g,s. |
| `coord_source` | string | `"auto"` | `auto`, `parameter`, `channel` | Where the per-pixel coordinate is read: "parameter" (from the PARAMETER axis, e.g. a phasor result), "channel" (the per-channel vector; needs ≥2 channels and no TCSPC), or "auto": the parameter axis when the item has one, else the channels. |
| `normalise` | boolean | `true` |  | Renormalise the fractions so Σ=1 exactly (recommended). False keeps the raw NNLS amplitudes. |
| `project_from` | array | none |  | Optional vertex indices to project FROM (drop): the op removes these components and renormalises the rest to Σ=1 — central projection from those vertices onto the opposite sub-simplex. []=none; [k]=remove component k (reduce N→N−1, e.g. subtract an additive-background vertex); keep only two to project onto that Cᵢ↔Cⱼ axis. Output then has (N−count) fraction slots named by the kept vertices; a pure-dropped pixel → NaN. |
| `rois` | array | `[]` |  | Optional ROI shape(s) on the XY plane; pixels outside read NaN (empty = whole image) |
| `sum_weight` | number | `1.0` |  | Weight of the Σ=1 constraint row against the coordinate fit, in units of one typical coordinate (the weight is scaled by the vertex coordinates' RMS, so it means the same on phasor coordinates of order 1 and on raw spectral intensities of order 1000). Only affects pixels OUTSIDE the simplex, where the fit must trade the coordinates against summing to one; a pixel inside satisfies both exactly. Larger = hold Σ=1 harder before the final renormalisation. |
| `vertices` | array | none |  | Endmember reference points (≥2). Each is an array of D numeric coordinates with an optional trailing string label, e.g. [0.8,0.05,"bound"]; or an object {"coord":[…],"label":"…"}. Coordinate dimension D must match coord_dims. |
<!-- parameters:end BarycentricMap -->

<!-- speed:begin BarycentricMap -->
## Speed and threads

**Uses every compute thread** — each pixel's fractions are its own solve, and the pixels are shared among the threads.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end BarycentricMap -->

**A missing sample**: a pixel with a missing coordinate is missing in the map. In the dialog *(0.9.58)*, an endmember drawn from an ROI is the mean of each channel over its measured pixels, and the plot's chromaticity leaves out a frame with a missing channel (it read 0).

## Design & implementation

*(v1.0.0 — first manual pass; the op predates it; the dialog (149b2): endmembers over the measured pixels; a frame with a missing channel left out of the chromaticity; v1.2.0 (156c) — the Stage 4 pass: `rois`, the note's counts and cautions, `coord_source` auto, the rows on the threads, the dialog's preview by the operation's solve; v1.3.0 (158, 0.9.101) — the solve on `unmix_fast`, the solver in the endmembers' own units; the dialog: the preview the map in every form, live, plane by plane, no Calculate, the endmembers written by Apply only; 158b — the dialog on the two pictures: the source's intensity, a picked source region the step's `rois`, the map's own regions, one cursor, the Channel row; the operation unchanged; 0.9.108 (160d, the independent review of 160c; the operation unchanged) — after *Apply — new* the dialog re-edits the new map (`inspect_new_result`): 160c's change to the dialog base sent it back to the old one, which the next *Apply — update tree* then replaced); 0.9.113 (162; the operation unchanged): the fraction space in the parameter row right of Calibration, the (g, s) plot and the two pictures sharing the width below; 0.9.114 (162b, the review of 162, H1 / M1 / L2–L4, and Kai's answers of 2026-11-22; the operation unchanged): the opening size a share of the screen, the fraction space's least height and histogram smaller, the pictures square and the (g, s) plot 2.2 : 1 at most, a tall window's spare height shared with the fraction space; *Drop them* after the fraction space in the tab order; 0.9.129 (162hd, the review of 162hc, N-4; the operation unchanged): the source picture of photons counts only those whose micro time is on the decay axis, as the map and the other two-picture dialogs do; 0.9.130 (162hd-b, the review of 162hd, N-5; the operation unchanged): a photon table that leaves out its frame or channel column has each photon counted in every frame or channel of the source picture, as the base's picture counts it - the column was read past its end; 0.9.131 (162hd-c, the review of 162hd-b; the operation unchanged): the source picture of photons is the base's own function (`OpDialogBase::photon_intensity_picture`) - the frame's T part compared (it compared the whole frame counter, T and Z together), Z pooled, and a photon of a table with no frame column counted in frame 0 as the base counts it (not in every frame, as 0.9.130 said))*

- Output is RESULT_ND with a PARAMETER axis of N fractions named by the vertex
  labels (falling back to l1…lN).
- Cost per pixel: for up to three endmembers at most seven small products
  (`unmix_fast`, no allocation; 1.3.0), else one tiny (D+1)×N NNLS solve — a
  single pass, the rows shared among the threads (1.2.0).
- Data types: **ND** (including phasor results). A phasor *cloud* is the natural
  scatter-native input; see `docs/FIMAS_Scatter_Op_Coverage.md`.
- See `docs/FIMAS_Barycentric_Mapping_Design.md` §3.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*

## Stage 3 §3.6 (2026-08-31, v1.1.0)

No MATLAB original exists for this analyser, so correctness was established
against a manufactured ground truth: points that ARE known convex combinations
of known endmembers. **Every mixture across the simplex is recovered to 2.4e-8**,
for two endmembers (a segment) and three (a triangle).

Two defects, both about answers that looked fine and were not:

1. **★ The Σ=1 constraint weight was not in the data's units.** The constraint
   competes with the coordinate rows in a least squares, so a fixed weight of
   1.0 means something different on phasor coordinates (order 1) than on raw
   spectral intensities (order 10³) — and the header advertises both uses. For a
   pixel INSIDE the simplex that is invisible, because the exact solution
   satisfies every row. Real noisy pixels land OUTSIDE it, and there the
   reported fractions moved with nothing but the scale of the numbers: measured
   on one geometry, **0.827/0.173 at coordinate scale 1 became 0.922/0.078 at
   scale 100** — a 15-point swing from multiplying the data by a constant. The
   weight is now scaled by the endmembers' own RMS, so `sum_weight` is
   dimensionless and the answer is scale-invariant; interior points are
   unchanged and still exact.

2. **★ Rank-deficient endmembers gave an arbitrary answer, silently.** If the
   endmembers do not span N dimensions — collinear, duplicated, or simply more
   components than the coordinate space can carry — infinitely many fraction
   sets fit each pixel equally well. NNLS returns one of them, sparsely, without
   complaint: three collinear vertices with the point at their midpoint returned
   0.75/0.00/0.25 rather than 0.00/1.00/0.00, both exact fits. The solver now
   reports rank deficiency, the operator warns, and **the result carries a note
   saying the fractions are not identifiable**. The case that matters in
   practice is **four endmembers on a single-harmonic phasor**: 2-D coordinates
   resolve at most three components, which is precisely why multi-harmonic
   phasor exists — stack a second harmonic with `coord_dims` [0,1,6,7] and the
   same four become identifiable (tested).

**Exterior pixels, specified.** A coordinate outside the simplex is projected
onto its nearest point — no negative fractions, still summing to one, i.e. the
closest physically possible mixture. A coordinate that no non-negative mixture
points toward at all (behind every endmember) is reported **NaN** rather than
handed the nearest vertex: "not a mixture of these components" is the honest
answer, and it is now tested as the specification rather than left to emerge.

**Also:** `help_text()` with a `### ` section per schema property (the operator
had none); a real `BarycentricMapDialog::load_params`, which restores the
**endmembers** — where you put them decides every fraction the map reports, so a
result that cannot restore them cannot really be re-opened; and the dialog's
`apply_new_btn_` no longer shadows the `OpDialogBase` member of the same name,
which had left the base's own hidden button in the widget tree as a second
"Apply — new" (the §3.6 dialog audit reported four Apply buttons on this dialog).

**Tests.** `tests/core/test_barycentric.cpp` gains: exact recovery of every
mixture across the simplex for 2 and 3 endmembers; scale invariance of exterior
points (and exactness of interior ones) at scales 1 to 1000; the rank-deficiency
report over six vertex sets including four-in-2-D and four-in-4-D; exterior
projection; and the not-a-mixture NaN case.

## v1.2.0 — the Stage 4 pass (156c, 2026-11-17)

Run on Kai's `cell1_-075um.sdt` (both blocks binned 8 × 8, block 0 unbinned)
and `TTT01.sdt`, on `Phasor`'s bare step and with two harmonics, and on a
two-channel image of the two detectors' counts: 62 steps, **every map
identical to 1.1.0 to the bit**. The dialog's step = the same step through the
Batch window's table = `fimas run` of the macro, cell for cell and note for
note, on both blocks.

**What the real file showed.**

1. **The dialog's preview was not the map.** For two and three endmembers the
   live preview used a closed form of its own — the nearest point of the
   segment, the clamped triangle — "differing marginally outside the simplex".
   With two endmembers every pixel off their line is outside. On the binned
   block, endmembers at the cloud's 2nd and 98th percentile: the preview
   differed from the map the operation then wrote at 7 934 of 8 192 values, by
   a mean of 0.06 and up to 0.32. The preview is now the operation's solve
   (`BarycentricSolver::unmix_fast`: the non-negative least squares optimum is
   the least squares solution on its own support, so for up to three endmembers
   it is the feasible subset of lowest residual, seven small products at most,
   without an allocation — 262 144 pixels in 10 ms where `unmix` takes 208 ms,
   the two agreeing to 6·10⁻⁸). The fast path is taken only where the two were
   measured to agree (`fast_path()`: endmembers that determine the fractions
   with a margin, `sum_weight` 0.01 to 1 000, coordinates of typical size 0.01
   and more) and is `unmix` itself elsewhere. The operation keeps `unmix`, so
   no map moves.
2. **A map could be 1.000 everywhere and say nothing** (endmembers the cloud
   lies beyond). The note now counts the pixels outside the simplex and gives
   the median distance to the mixtures beside the endmembers' span; the lane
   warns at half the pixels outside, or a median distance above a quarter of
   the span. A pixel exactly on an edge has a fraction of 0 too and is not
   counted as outside (the count needs the coordinate off its mixture by more
   than 10⁻⁶ of the span). The counts are of the map as written: after a
   projection, and with raw amplitudes that are all 0 counted as no mixture.
   The median is the lower median, from a histogram of the distances (bins of
   the span / 2 048, so the list of them is not held: it was half the
   operation's memory again).
3. **A step sent by the Batch window's table was refused on a multi-channel
   image.** The schema declared `coord_source`'s default as `parameter`; the
   table sends every declared default; the bare step chose the channels by
   itself. The default is `auto` now, and a name that is none of the three is
   refused with the reason (it ran as `parameter`).
4. **A re-opened step lost its `sum_weight` and `normalise`**, and a step on
   four coordinates (two harmonics) was opened as a step on two, to be written
   over the result on Apply. The first is kept; the second is refused with the
   reason. From the review: a step's region is kept likewise (the operation
   reading `rois` is what made losing it matter); a step of endmember spectra
   on a multi-channel image came up as the direct form and is that step now;
   endmembers are written with twelve digits (six decimals rounded a re-opened
   step, and left the preview 4·10⁻⁵ from the map for handles close together);
   `coord_dims` written `[0.0, 1.0]` and the legacy `{g, s}` endmembers
   restore.
5. `rois` was documented and never read. The operation reads it
   (`roi_contract`: an optional restriction, NaN outside).
6. NOT IDENTIFIABLE went to the console; it is the lane's warning too. A
   `project_from` index that is no endmember, a `project_from` naming every
   endmember (nothing is projected) and an entry of `vertices` with no number
   (left out) are said.
7. The rows are shared among the threads: block 0 unbinned (512 × 512), two
   endmembers, 339 ms on one thread before, 373 ms on one and 189 ms on two
   now (the counts and the distance cost a tenth on one thread).
8. *Phasor*'s **Barycentric unmix →** with nothing calculated opened this
   analyser on the FLIM item, where it cannot run, and wrote the components
   onto that item. It says to Calculate first.
9. The cursor row of the Region list says why its dot is absent when the last
   click was on a picture that is not x against y (`cursor_missing`).

**The independent review** (its own harnesses; 55 mutants of the operation and
the solver, 19 of which the first ten tests did not notice). Confirmed: no map
moves (226 base-against-new rows), the threads, the region, the note's counts,
the Batch table's step, the (g, s) preview. Corrected from it: the outside
count taken before a projection and the valued count after ("199 of 1
pixels"); an empty region and all-zero raw amplitudes passing without a word;
"outside the simplex" said of two endmembers where the count is of pixels
beyond an end; the lost region and the lost spectra on re-open; the step's
hidden extras; `unmix_fast` trusted outside the range where it agrees with
`unmix`; the list of distances; a `coord_source` that is no string. Left: the
direct form on a multi-channel image (Known Issues; put to Kai, who ruled on
2026-11-18 to leave it as it is).

**Found, not changed (each moves a number or the form): for Kai.** The direct
form on a multi-channel image: the preview is each channel's share, the map is
not; the same step with `sum_weight` 0 is the preview exactly. The default
`sum_weight` (the nearest point of the simplex has the lowest scatter on the
twin). The operation on `unmix_fast` (twenty times faster, maps moving by at
most 6·10⁻⁸). `unmix` itself on coordinates far under 0.01 (its tolerances are
absolute: an error of 0.001 at a scale of 10⁻³, no value under 10⁻⁵). Whether
the dialog's Region list should restrict the map as well as highlight. The
dialog writing `barycentric_vertices` on the item when it is closed without
Apply.

**Tests.** `test_barycentric` + 3 (`Barycentric156c.*`: `unmix_fast` is
`unmix` inside and outside the simplex, at three weights, normalised and raw,
for seven endmember sets; where the fast path is taken). `test_barycentric_map_op`
6 → 21 (`BarycentricMap156c.*`: the contract, the note against a recount with
the solver, each caution held to its rule, a map with no value, the region,
the step through the Batch table on both sources, what was not done, NOT
IDENTIFIABLE to the lane, the threads; after the review: the map's cell is
`unmix` to the bit and not `unmix_fast`, the outside count's two conditions,
the distance caution's median, quarter and span, the counts after a
projection, raw amplitudes, an empty region, `sum_weight` 0). Not held by a
test: that the rows are in fact sent to the threads, and the tally's freedom
from a race (the review's thread sanitiser run: none).

## v1.3.0 — the solve, and the dialog (158, 2026-11-18)

Kai's rulings of 2026-11-17 on what 156c left: "fast solve is better" (B3),
the solver in relative units (B6), "preview follow the map" (B1), "live is
better, as long as you make sure the parameter changes are all updated the
result live. Then we don't need the calculate button" (B5), and "Plane by
Plane and allow sampling through them" (B7). Measured on his files and the
twin, and shown to him, before staging.

**The operation.**

1. **The per-pixel solve is `BarycentricSolver::unmix_fast`** — `unmix`'s
   optimum without an allocation for up to three endmembers that determine
   the fractions with a margin, and `unmix` itself where the two were not
   measured to agree: four endmembers and more, and a set the margin refuses —
   which depends on the weight as well as the endmembers (three endmembers on
   Kai's files took the fast path from about `sum_weight` 0.1 to 10). On
   Kai's files (156c's 62 steps on both blocks of `cell1_-075um.sdt` binned
   8 × 8, block 0 unbinned and TTT01; 18 157 568 cells) 42 838 cells differ,
   by at most 5.96·10⁻⁸ — one float rounding — with no value gained or lost,
   no fraction moving to or from 0 and no note changed; the review's 107
   well-conditioned steps (weights 1 to 10⁴, `project_from`, raw amplitudes,
   two harmonics, stacks, U16, regions, images of channels) the same. Two and
   three endmembers at the default weight: block 0 unbinned 347 – 706 ms →
   23 – 35 ms; TTT01 166 – 556 ms → 17 – 32 ms; elsewhere about the same time.
   The twin (156c's `tb156`, 15 rows): identical to the printed digits.

   **What moves more than a rounding** (the review; checked against the exact
   optimum, every subset of the endmembers solved in long double): a small
   weight and nearly collinear endmembers, where 1.2.0's absolute tolerances
   stopped short of the optimum. Three endmembers inside the cloud of
   `cell1_-075um.sdt` block 0 binned 4 × 4: at `sum_weight` 0.01 1.2.0 was up
   to 5·10⁻⁴ from the optimum (37 values off by more than 10⁻⁵, the outside
   count 7 311 for 7 296), 1.3.0 3·10⁻⁶; at 0.005 2·10⁻³ (279 values) against
   9·10⁻⁵ (8). Endmembers 10⁻⁴ off a line (`cell1-para_045.sdt` block 1
   binned 4 × 4, weight 1): 1.2 · 10⁻² against 4·10⁻⁴. Such a set is barely
   identifiable: at weight 0.01 both are far from the optimum (20 802 values
   off against 495). In every case the 1.3.0 map is the nearer.
2. **The solver works in units of the endmembers' own RMS coordinate** (the
   coordinate rows and the pixel's coordinate divided by it; the Σ = 1 row was
   already scaled so). Its tolerances were absolute: with two or three
   coordinates of the order of 10⁻³ the fractions were off by up to 0.004, at
   10⁻⁴ by up to 0.93, and under 10⁻⁵ there was no value; with 64 channels the
   same at 10⁻⁴ (0.90) and under. Now the fractions do not depend on the
   data's scale (10³ to 10⁻⁹ checked), and `unmix_fast`'s "coordinates of
   0.01 and more" condition is gone. Normalised spectra of 4 to 4 096 channels
   (156c's review expected them to suffer): identical before and after.

**The dialog.**

3. **The preview is the map in every form.** The direct form on a
   multi-channel image (the channels as the components) showed each
   channel's share of the pixel's sum; it is the operation's unmix against
   the unit endmembers at the step's weight and normalise now, and the
   endmember spectra form uses the spectra as the step writes them (twelve
   digits). A pixel with a missing channel has no value, as in the map (it
   read 0). Measured offscreen on three and four windows of block 0's decay,
   with a missing, a negative and an empty pixel: preview = map at every
   value (0.9.100: every value differed). The fraction-space square of two
   kept components places each pixel by the same solve (it placed the
   channels' shares, and for spectra a solve of its own on the values clamped
   at 0). See the ⚠ above: on raw counts that map is far from the shares.
4. **Live, and no Calculate.** Every change the step holds — a handle
   dragged, a value typed in the components table, a component unticked,
   **Drop them**, the plane — re-solves the preview, and each was checked
   against the map of the form's step at that moment (0 values off; the check
   itself sees a preview left stale by one handle moved without the signal:
   8 192 values off).
5. **The preview's resolution follows what the solve costs**: every pixel
   where the solve takes `unmix_fast`'s own path, else about 65 536 points
   (it went by the number of endmembers: three at `sum_weight` 100 were solved
   in full by NNLS, half a second a re-solve on 512 × 512). The endmembers
   found automatically come from pixels measured in every channel (one with a
   missing sample put a NaN into the step, which then failed to parse —
   "need ≥ 2 vertices"); "nan" or "inf" typed into the components table is
   not taken.
6. **Plane by plane.** The frame and Z rows show one plane
   (`SlabSlider::set_single_plane`: no edge to grab, the wheel and a right
   double-click do not widen); the preview of planes 0, 1 and 2 of a twin of
   three different frames is the map's plane each time. 0.9.100 took the
   widening and pooled the planes, intensity-weighted by a toggle that went
   with it.
7. **The endmembers are written by Apply only.** A close or Cancel wrote the
   handles onto the source item (`barycentric_vertices`), and *Phasor*'s and
   *NC-PCA*'s **Barycentric unmix →** wrote the components onto the map at
   once. Now Apply writes them — a new map, or an inspected result updated in
   place, or each trial's map through a trial set — and the hand-off is kept
   in memory for the dialog it opens (taken once). On an image of channels
   nothing is written (above).

**The independent review** (its own harnesses: 151 steps base against new and
against an exact long-double optimum, 68 340 random points `unmix_fast`
against `unmix`, an offscreen cell of its own, 26 mutants). Confirmed: the
scale independence (10³ to 10⁻⁹: the map at scale 1 within 5·10⁻⁷, the counts
the same), `unmix_fast` = `unmix` to the bit wherever the fast path is taken,
preview = map after every change it tried, one plane under every gesture, the
endmembers written by Apply only. Corrected from it: the endmembers found
automatically on an image with a missing sample (a NaN in the step; "nan"
typed in the table likewise); the claim that maps move only by a rounding
(above); the fast path's range and so the speed claim (the default weight);
the preview's stride by the number of endmembers; the Apply and Cancel
tooltips speaking of Calculate (in every dialog without one); the channel
forms writing the spectra's first two numbers onto the image; a trial-set
Apply writing onto the first trial only; the direct form's wording. Left (not
158's, or not to be changed without Kai): the preview left stale when the
source is changed in place under an open dialog; a phasor map with a channel
axis shows channel 0 with no row for the others (158b); coordinates of
10^±154 and beyond, where the RMS itself under- or overflows; `sum_weight` of
10⁷ and above, where both versions lose the optimum.

**Tests.** `test_barycentric` + 2 (`Barycentric158.TheFractionsDoNotDependOnTheScaleOfTheData`: two
coordinates at 10³ to 10⁻⁹ and 64 channels at 10⁻⁶, `unmix` and
`unmix_fast`; the fast path now taken on coordinates of 10⁻³;
`Barycentric158.TheRankTestIsRelativeToTheEndmembers`: endmembers 10⁻⁷ and
10⁻¹¹ off a line at three scales). `test_barycentric_map_op` + 2
(`BarycentricMap158.TheMapsCellIsUnmixFastToTheBit`;
`BarycentricMap158.TheDataScaleMovesNeitherTheMapNorItsCounts`: the map and
the outside count at 10⁻³, 10⁻⁶, 10⁻⁹ of the scale). The review's mutants of
the "on the simplex" test and of the rank threshold, which nothing noticed,
are caught by the last two. The dialog's changes are held by the offscreen
cell (`h/c158/cell/d158.cpp`), not by a test.

## After *Apply — new* (160d, 2026-11-20, 0.9.108)

*(BarycentricMap stays 1.3.0: the operation is not changed and no map moves.)*
This dialog decides for itself what it re-edits (its constructor sets the
base's `analysis_mode_` / `base_result_id_` when it is opened on one of its
own maps; it does not call `retarget()`, which would also put it onto every
result an ordinary Apply makes). 160c gave the base one place where an
*Apply — new* ends (`end_apply_new`): a dialog on the base's targeting is on
the new result by `retarget()`, Exp Fit and Phasor by their
`inspect_new_result` — and any other dialog was put back onto the result it
had been inspecting. That "other" was this dialog, which 160c did not
measure: after an *Apply — new* it re-edited the OLD map again, and
*Apply — update tree* replaced it (the review's harness: the old map's step
changed to the moved vertex, the new map untouched; on 0.9.106 the same click
made a third item and replaced nothing). Now `inspect_new_result` does for
the new map what the constructor does for a map the dialog is opened on —
the result re-edited, its recorded endmembers, the title, the Data item row
— and the base no longer sends a dialog back to the old result when a new
one was made and it cannot go onto it: it is left computing new items, and
says so on stderr. Measured offscreen on the real MainWindow, on a
multi-channel image and on a phasor result, against the 0.9.107 viewer:
after *Apply — new* the dialog is on the new map; *Apply — update tree*
writes the new map, the old one is untouched, no item is made and nothing is
asked (0.9.107: the old map rewritten).

## The dialog on the two pictures (158b, 2026-11-18)

*(BarycentricMap stays 1.3.0: the operation is not changed and no map moves.)*
Kai's rulings of 2026-11-17: **D1** "The cursor/ROI design should be
consistent throughout ... selection of cursor/roi in the preview images
should match as well as corresponding traces and plots (scatter)"; **D2**
"the ancestor intensity is the source. although not necessarily the FLIM data
only, the barycentric mapping can be applied to other data type too, e.g. RGB
or other multichannel data"; **D3 / B4** a picked source region restricts the
map; and 2026-11-18: "a phasor map with a channel axis must be able to show
every channel, not only channel 0".

- **The base's design and code** (`op_dialog_pictures.cpp`,
  `enable_two_pictures`): two `AnalyserPane`s, the source list, the map's
  list, the clipboard, the Manager's selection, one cursor. The dialog's own
  part is its hooks: `source_picture` (the intensity of `source_item()` — the
  nearest ancestor on the input's x-y grid that is an image and not a map of
  parameters; an image of channels is its own), `pictures_plane` (the
  dialog's plane, not the active panel's), `pictures_result` (the live map),
  `pictures_region_changed`, `pictures_result_applied`,
  `pictures_cursor_relatives` (new in the base: a click may move the cursor
  on a relative of the pictures' grid — the image, the result).
- **The map is an item.** The fraction picture was a widget of the dialog's
  own (`BarycentricPreview`, gone). It is now a transient item on the input's
  grid (`live_id_`, hidden from the tree as a Calculate preview is), written
  in place at every re-solve and removed when the dialog closes: the base's
  map pane shows it, the cursor is on its grid and the map's regions have an
  item to belong to. Where the solve is slow and the preview takes every
  n-th pixel, each solved value stands on the pixels it represents.
- **The region is the form's.** `region_rois_json()` is what `build_params`
  writes and what the preview masks with, through the same parse the
  operation uses: the picked source ROI, else a re-opened step's region that
  is not among the item's ROIs. The preview is re-solved when that text is
  another than the one it was solved with (a pick, a drag of the ROI, the ROI
  moved on the main viewer).
- **The base**: `follow_map_channel` — the map pane's Channel selector is put
  on the decay's channel when that channel changes and when a map is first
  shown (Exp Fit, NTC: the picker was the pane's own and started at 0); a
  channel picked in the pane by hand stands until the decay's changes.
- **+ Endmember from ROI** (an image of channels) reads the ROI picked in
  Region (source) and puts the list back on *Whole image*: the ROI was a
  reference to read a spectrum from, not the map's region (without that the
  map was left restricted to the last reference — the review's M4).
- **What behaves differently**: the Region list is single-select and its row
  is the step's region (it was a multi-select highlight list with a "Cursor
  pixel" row, mirrored into the main viewer's ROI selection — that echo is
  gone; the Manager's selection is followed as in the other analysers); **+
  Endmember from ROI** reads the one ROI picked there; the map picture's
  contrast strip is the pane's (fractions on [0, 1], a calibrated value on
  its own range); the dialog is larger (1 280 × 760).

The cell (`h/c158b/cell/d158b.cpp`, offscreen, the real MainWindow, Kai's
`cell1_-075um.sdt`): the source picture against the decay summed; the live
item against the solved fractions; the preview against the map of
`build_params()` with a region, after the region is moved, and under *Whole
image* (the control); Apply's result against the preview; the re-opened
result's row; a region no longer on the item; the cursor on both pictures and
in both plots, a click on either; an image of three channels; a two-detector
phasor map channel by channel (the control: the other channel's map
differs); NTC's map pane following the decay's channel.

**The independent review** (its own offscreen harnesses on a synthetic pair
and on `cell1_-075um.sdt`, valgrind 0 errors): no High; four Medium, all
fixed — the live map's item left in the store by the two exits that send no
close event (a trial-set Apply, a close asked for while Apply ran: now on
`QDialog::finished`); the cursor no longer the dialog's once the viewer showed
the result an Apply made (the applied results are counted); a region held
beside the form still written while Region (source) showed another row picked
(a picked ROI is the region by whichever route it was picked); **+ Endmember
from ROI** leaving the map restricted to the reference. Low, fixed: the
operation's help on `rois`; Link T/Z putting the Channel row on 0 for a
one-channel image; the region's text built at every scene change (a key
now); the source picture not re-read after the image was edited in place; one
component left showing a blank map; the contrast strip too narrow and the
values' caption gone; the plane read twice in the base; comments and
documents. Low, left (Known Issues): the live map marks the session changed
and is listed where transient items are not filtered — as every Calculate
preview is; the strided preview.
