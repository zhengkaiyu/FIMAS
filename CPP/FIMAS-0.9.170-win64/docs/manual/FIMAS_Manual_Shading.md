# Shading — the illumination evened over the field and along z

In vivo the brain's curvature leaves the field of view unevenly lit; in a
z-stack the laser power is not the same at every plane and the light is
attenuated with depth (Kai, 2026-10-23: "to generate good evenly intensity
images in 3D, this correction is needed"). Shading estimates the illumination
field from the data itself — or from a flat-field image — and takes it out,
so an evenly bright image, stack or movie remains.

## At a glance

**What it is for.** A field that is brighter in the middle than at the edges
(a vignette, the curvature of the tissue, an objective's fall-off), a gradient
across it, a stack whose deep planes are dimmer than its shallow ones — the
slow, large-scale variation of brightness that is the illumination and not
the specimen. It is applied to every frame of a movie alike: the field is
read from the movie as a whole.

**When to use it — and when not.** Use it before anything that compares
brightness across the field or between planes: a threshold, a segmentation,
a count of cells by intensity, a ratio between regions, a 3-D rendering. Do
not use it to flatten structure: `surface` (the default) fits a low-order
polynomial under the structures and `smooth` reads block medians at a scale
larger than the cells (an eighth of the field), but a specimen that is itself
brighter on one side (a labelled region, a gradient of expression) will be
flattened too — compare the field (`companion`) with what you know of the
specimen. A background
that varies in TIME is Detrend's; noise finer than the cells is Filter's.

**Choosing the parameters.** `reference`: the image the field is read from —
the movie's time **mean** (default), a **frame range** (`ref_frames`), a
per-pixel **percentile** over time (`ref_percentile` 50, the median, ignores
transients), or a flat-field **item** (`ref_item`: a uniform slide's image
of this picture's size, taken on the same microscope; a movie's time mean,
the black level taken off it too). An inner axis — a decay, a parameter
stack — is summed for the reference, and every inner plane is corrected by
the same field. `method`, the field
over x-y: **surface** (default) — a polynomial of `order` (2 by default)
fitted asymmetrically to the reference (while it is found, a point above the
surface within the ground's noise weighs `asym` 0.05, a structure a hundredth
of that, a point below 1; found, it is centred in the ground's noise): the
illumination under the structures; a vignette, the tissue's curvature and an objective's fall-off
are smooth and large, and a low-order surface is what they are; **smooth**
— the reference cut into blocks of `scale` px or `scale_um` (0 = an eighth
of the field's width), each block's **median**, interpolated bilinearly back
to every pixel: an irregular illumination read at the block centres as it is
(a cell covering less than half a block does not move its median; a heavy
Gaussian, the first idea, shrank a vignette to half its depth); **none** — no
x-y correction, z alone. `z`: **profile** —
each plane's brightness (`z_stat` of the reference: the mean, the median or a
percentile, `z_percentile` 90 for the brightest structures) smoothed along z
(`z_fit` smooth, σ `z_scale` planes), or an exponential of depth fitted
(`exp`), or — for a stack whose laser power was ramped linearly with depth,
not quite perfectly (Kai, 2026-10-24) — an exponential of depth under a
linear power ramp, (p₀ + p₁·z)·e^(−z/λ) (`exp_linear`; the note says λ and
the ramp it found), or a parabola (`poly2`); the brightest plane is kept and
the dimmer ones raised to it. On real tissue the plane **median** (or the
90th percentile) reads the planes better than the mean, which the structures
pull. `correct`: **divide** — a multiplicative shading: (I − `bg_offset`)
/ field + `bg_offset`, each plane's mean kept (the field is normalised to the
plane's mean, and to the brightest plane along z). Set `bg_offset` to the
detector's black level (a dark frame, or the histogram's dark end): the field
is read from the reference above it — read with the black level in it, a
vignette is shallower than it is and a stack's deep planes brighter than they
are, and the correction falls short by that much; **subtract** — an additive
one: the field's departure from its level (the brightest plane's mean) taken
off. `max_gain` (10) caps how far a dark part of the field is raised against
its plane's mean: the field is floored at 1 / max_gain, and the note says how
much of the field hit the cap. `channels`: those corrected (each has its own field); the
others are copied.

**What you get, and how to read it.** `<name>_shading` (float), of the
input's shape; with `companion`, `<name>_shading_field` — the field S (x, y,
z, channel), mean 1 on each plane × the plane profile — which is what was
divided out: look at it to see whether it is the illumination or the
specimen. The note: the field's span (brightest / dimmest), the share of it
at the gain cap, and the plane profile (with z); the headline numbers in the
metadata as `root|result|Shading|field_range`, `capped_fraction`,
`profile_min` (the dimmest plane against the brightest; 1 without z) and
`photons_kept` (−1 unless photons were thinned). Photons are **thinned** to
the field: the bright parts are brought down to the dimmest (keep = S_min /
S), the decay kept — a photon list cannot be raised — or, with `spc_output`
nd, the counts movie is corrected (raised).

**The dialog** (the standard analyser frame; 1.1 in increment 129, 1.1.1 in
131). On top
the choices (the µm | px switch in *The field over x–y*) and beside them the
picture: the plane chosen (frame, z, channel) **corrected live** — or the
input, or the field, by the Picture choice; the field is estimated from the
reference once per choice of the parameters that shape it (the movie read
once; stepping through the planes or the pictures does not read it again)
and applied to the plane shown at once. An item over 4 M values shows the
input at the plane shown until Calculate. After Calculate the picture is the
result at the plane shown — the Frame / z / Channel spins (the frame and z
each with a slider beside the number) step through it, the pane's own
pickers stay hidden. In the middle Copy ▸ Calculate ▸ Apply.
Along the bottom the **trace** before (grey) and after (blue): at the cursor
± a bin (the pixel clicked in the picture or in the main viewer; the bin is
the viewer's cursor bin, the two kept in step), in the selected regions of
the ROI list, or the medians (of each plane along z, each frame along t,
each column across x: the ground under the cells, a flat line after) —
along z on a stack (a click or a drag on the plot shows that plane, which the
row says beside the axis — and, traced across x on a stack, it offers *along
z* as a link), along t on a movie (that frame), or across x of the plane shown; with the planes evened, the
plane brightness read from the reference and the profile used instead
(after Calculate from the result's metadata, `profile_c<c>` and
`plane_stat_c<c>`). The standard trace tools, and the result text to its
right.

## Batch parameters

```json
{"method":"surface","order":2}
{"method":"surface","order":2,"z":"profile","z_fit":"exp"}
{"reference":"percentile","ref_percentile":50,"method":"smooth","scale_um":50,"bg_offset":100,"companion":true}
```

A bare step `{}` is the order-2 surface of the time mean, divided out — the
dialog as it comes up.

<!-- examples:begin Shading -->
## Worked examples on the template data kit: Shading

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f21_morphology.fimas`, item `cells_field`** (a field of nine round cells of known size (two pairs in contact, one at the edge) on a noisy ground, and a z stack of a filled cell (a soma with two processes) of known volume)

```json
{"companion":true}
```

the illumination of a field of cells on an even ground: the surface fitted under the cells is flat (the field spans under 1.05x) and the picture is handed on as it was, the field beside it. It returns: the result's `field_range` = 1 (within 0.05); the number of items it gives = 2.

**`f21_morphology.fimas`, item `cell_stack`** (a field of nine round cells of known size (two pairs in contact, one at the edge) on a noisy ground, and a z stack of a filled cell (a soma with two processes) of known volume)

```json
{"method":"none","z":"profile","z_stat":"median"}
```

along z alone, each plane's median: a stack lit evenly at every depth has a flat profile - the dimmest plane within 3 % of the brightest. It returns: the result's `profile_min` = 1 (within 0.03).

<!-- examples:end Shading -->

<!-- parameters:begin Shading -->
## Parameter reference: Shading 1.1.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `asym` | number | `0.05` |  | surface: while the surface is found, the weight of a point above it within the ground's noise (a structure, over 3 noise widths above, a hundredth of it); points below weigh 1, and once found the surface is centred in the ground's noise |
| `bg_offset` | number | `0.0` |  | The detector's black level (data units): the field is read from the reference above it, the divide acts above it and keeps it |
| `channels` | array of integer | none |  | The channels corrected (empty = all); the others are copied |
| `companion` | boolean | `false` |  | Also output the field S (x, y, z, channel) as <name>_shading_field |
| `correct` | string | `"divide"` | `divide`, `subtract` | divide: a multiplicative shading - the value above the black level divided by the field (each plane's mean kept); subtract: an additive one - the field's departure from its level taken off |
| `max_gain` | number | `10.0` |  | The largest factor a dark part of the field is raised by against its plane's mean - the brightest plane's with z on (the field floored at 1 / max_gain) |
| `method` | string | `"surface"` | `surface`, `smooth`, `none` | The field over x-y: surface (default) = a polynomial of `order` fitted asymmetrically under the structures (a vignette, the tissue's curvature, an objective's fall-off); smooth = the medians of blocks of `scale` px of the reference, interpolated (an irregular illumination, read as it is); none = no x-y correction (z alone) |
| `order` | integer | `2` |  | surface: the polynomial's order (1-4) |
| `ref_frames` | array of integer | none |  | reference frames: [first, last] (last -1 = the end) |
| `ref_item` | integer | none |  | reference item: the flat-field item's ID (a uniform slide's image of this picture's size) |
| `ref_percentile` | number | `50.0` |  | reference percentile: the percentile over time, per pixel |
| `reference` | string | `"mean"` | `mean`, `frames`, `percentile`, `item` | The reference image the field is estimated from: the movie's time mean, a frame range (ref_frames), a per-pixel percentile over time (ref_percentile; the median is robust to transients), or a flat-field item (ref_item) |
| `scale` | number | `0.0` |  | smooth: the block size in px (0 = an eighth of the field's width; at least 2) |
| `scale_um` | number | none |  | smooth: the block size in um (overrides scale) |
| `spc_output` | string | `"events"` | `events`, `nd` | Photons: thinned to the field (the bright parts brought down to the dimmest; the decay kept) or the counts movie corrected |
| `thin_seed` | integer | `12345` |  | Photons: the thinning's random seed |
| `z` | string | `"none"` | `none`, `profile` | Along z: none, or profile = each plane's brightness (z_stat of the reference) smoothed or fitted along z, the brightest plane kept and the dimmer ones raised to it |
| `z_fit` | string | `"smooth"` | `smooth`, `exp`, `exp_linear`, `poly2` | z: the profile smoothed along z (z_scale), an exponential of depth fitted, an exponential of depth under a linear power ramp (exp_linear), or a parabola |
| `z_percentile` | number | `90.0` |  | z_stat percentile: which |
| `z_scale` | number | `1.0` |  | z_fit smooth: sigma in planes |
| `z_stat` | string | `"mean"` | `mean`, `median`, `percentile` | z: the statistic of each plane that is its brightness |
<!-- parameters:end Shading -->

<!-- speed:begin Shading -->
## Speed and threads

**Uses every compute thread** — the reference is read with the rows shared among the threads, the planes' surface fits or block medians are shared among the threads (one plane: one core), and the correction of every frame and plane is shared among the threads.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end Shading -->

**When the input's calibration is edited** *(0.9.132; Kai, 2026-11-30)*. The item this operation made takes the new step and stays up to date on x, y and z when its scale is in pixels (`scale`); with `scale_um` a change of pixel size puts it out of date, as a change of the frame time or the decay bin width does. See *A calibration passes down* in the main manual.

## Design & implementation (1.0.0, Stage 4 increment 128)

*(FIMAS 0.9.132 (162he), the operation unchanged: `keeps_calibration` — its item takes a calibration edit of its input as the new step, nothing recomputed, on x, y, z with the scale in pixels (`test_calibration_down`))*

- **`ops/shading.{h,cpp}`**: `parse` / `resolve` (the block size in px
  through the pixel size; the default an eighth of the field; z refused on one
  plane); `field` — the reference per channel (the time mean / a frame range
  / a per-pixel percentile, the inner axis summed; or the flat-field item),
  read above `bg_offset` for a divide; the x-y shape N by `smooth` (block
  medians, an empty block its nearest neighbour's, bilinear from the block
  centres, the line through the last two centres carried past them to the
  edge — held flat, the outer half-block of a vignette was under-corrected)
  or `surface` (the monomials up to `order` on coordinates in [−1, 1],
  weighted least squares through Eigen on a subsample of at most ~65 k
  pixels, nine rounds of reweighting in two phases: six to FIND the ground —
  a point under the surface weighs 1, one above it within the ground's noise
  (σ = 1.4826 × the median |residual| of the points under) `asym`, a
  structure over 3 σ above a hundredth of that (a field a fifth covered by
  cells of 2.5× the ground tilted a plain asymmetric fit by 17 %) — and three
  to CENTRE the surface in the ground's noise, a point within the noise
  weighing 1 on both sides (left at the noise's lower edge, the surface read a
  field too dim where the noise is large — shot noise in the bright middle —
  the corners +35 % at 12 % noise; centred, within 3 %); the planes shared
  among the threads), each plane of N to mean 1; the plane profile P from the
  plane statistics, smoothed in the log with Filter's Gaussian along z — the
  series extended past each end by its odd reflection, so a trend runs
  through the end (a renormalised kernel sat 7 % low at the end of e^(−z/8),
  and that became the profile's maximum) — or fitted (ln stat against z; a
  parabola; or (p₀ + p₁·z)·e^(−z/λ) with λ by a search over a log-spaced
  grid of 1/50 to 100 stack depths narrowed by a golden section, p₀ and p₁
  by linear least squares at each λ — the ramp and the attenuation tell apart
  through the curvature), normalised to its maximum; the plane statistics
  and the profile go into the result's metadata (`root|result|Shading|
  plane_stat_c<c>`, `profile_c<c>`) for the dialog's plot; S = N · P floored at
  1 / `max_gain`; `compute` — the divide or the subtract over every
  frame, across the pool; for photons the keep probability S_min / S.
- Shared by the plugin and the dialog, so the live plane is the result.
- Data types: **ND** (any element type; F32 out), **SPC** (thinned events,
  or the counts movie), **scatter** (the binned view).

### Tests (`tests/core/test_shading.cpp`, 6)

Parse, resolve and describe (surface the default; the smooth block an eighth
of the field, or µm through the pixel size; z on one plane refused); a
parabolic vignette (0.4 at the corners) over a flat field with small cells
divided out by the surface within 2 % at the corner and the edge, by the
block medians within 4 %, the plane mean kept, the field brighter at the
centre; the surface under bright cells follows a 3× gradient within 5 %; a
stack dimmed by e^(−z/8) evened within 2 % by the exponential profile and
within 5 % by the smooth one, the brightest plane kept; the gain cap (a 1 %
corner raised by more than 2× and by no more than the cap), subtract on a
gradient, a channel copied; photons thinned to a gradient's level within
Poisson error, and the counts movie corrected.

History: **1.0.0 2026-10-23** (increment 128, Stage 4): the operator, with
Kai's go of 2026-10-23. **1.1.0 2026-10-24** (increment 129, Kai's feedback of
2026-10-24): `z_fit` exp_linear, the plane statistics and the profile in the
result's metadata; the dialog's trace (the cursor, the regions, the medians;
along z, t or across x, the plot choosing the plane) and its plane-shown
spins driving the pane. **1.1.1 2026-10-24** (increment 131, Kai's check of
Filter 1.1.0 on the same frame): the dialog — the frame and z with a slider
beside the number, the trace row saying how the plot chooses the plane; the
operation unchanged.

**A number written as text** *(0.9.115)*: Shading reads `asym`, `bg_offset`, `max_gain`, `order`, `ref_percentile`, `scale`, `thin_seed`, `z_percentile` and `z_scale` from text too (`"0.5"` as 0.5 — its reader, `num()` in `ops/shading.cpp`), so a step an older Batch window wrote with such a number as text ran with it, and no note says otherwise (`reads_number_text`; until 0.9.115 the note said it ran at the default, which was not true). `scale_um` is read as a number only.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
