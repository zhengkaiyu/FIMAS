# FRAP — fluorescence recovery after photobleaching (FRAP)

**What it does.** You bleach a region — a spot, a line, a small area — and
record how the fluorescence comes back as unbleached molecules diffuse in.
The analyser fits the **physics** of that recovery on a 2-D surface (a
membrane, a thin layer) and gives the diffusion coefficient **D** with its
standard error, the **immobile fraction**, the acquisition **fade**, the
geometry's diffusion time **τ_D** and the half-time **t½**, and — when you ask
— the diffusion **tensor** (anisotropic diffusion) or the **binding** rates
kon\*/koff. The equations are the ones the field uses (Axelrod 1976,
Soumpasis 1983, Sprague 2004, the strip) and a numerical forward model of the
same physics; they are written out in `docs/FIMAS_FRAP_Models.md`.

**When to use it.** Any FRAP recording: a movie of the bleach and its
surroundings (the usual imaging FRAP), a Pre / Post pair as the Leica FRAP
wizard stores them, or just a recovery trace exported from a ROI or a spot
photometer.

## At a glance

**What it is for.** FRAP fits the recovery of fluorescence after a bleach on a
2-D surface. It gives the diffusion coefficient D with its standard error, the
immobile fraction, the acquisition fade, τ_D and t½, and on request the
diffusion tensor or the binding rates. It reads a movie, a Pre / Post pair or a
recovery trace: dense data, scatter data, or photon (SPC) data as photon
counts.

**When to use it — and when not.** `mode: movie` suits a movie of the bleach
and its surroundings. `mode: curve` suits a trace, or a classic recovery-curve
equation. `mode: map` is a diagnostic only. The operation refuses a run with no
pre-bleach frames, fewer than 3 post-bleach frames after `bleach_frame`, or a
pre item of another XY size. Since 0.2.151 it also refuses, with the reason, a
movie it cannot normalise: "The read region has no signal before the bleach
(its pre-bleach mean is zero or not a number), so the recovery cannot be
normalised."

**Choosing the parameters.** `pre_frames` and `bleach_frame` come from the
protocol; the dialog's bleach row with A on (*Detect*) reads them from the drop in the bleach region's
trace. `bleach_T` and `gap` come from the instrument: how long the bleach took,
and the interval from its end to the first post frame. `geometry` is what was
bleached: `spot` (a point or laser spot), `disk` (an area), `strip` (a line) or
`rect`. `bleach_roi`, drawn on the bleach, seeds the centre and the size.
`aniso` and `binding` are for when the residual movie shows structure under the
simpler model. In curve mode the equation and the size must be the
experiment's. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** `<name>_frap` holds the summary planes;
the ones that matter are `D` and `D_se` (µm²/s), `imm`, `k_fade` (1/s), `tau_D`
and `t_half` (s), `chi2_red` and `regime`. Lengths are in µm when the item has a
pixel size on both axes. With none, or on one axis only, D is in px²/s, the size
and the centre are in px (a typed `size` is read in px, `D0` in px²/s), and the note
says so. The default `D0` of 1 is then usually far below the movie's D, and the fit
can end in the D = 0 / immobile = 1 corner: give one in px²/s.
Pixels that are not square (more than 1 % apart) are refused, because the model
has one pixel size: resample the item first *(2.0.4)*. `<name>_recovery` is the region's
F/F_pre with the model and the residual; movie mode adds `<name>_fit` and
`<name>_resid`. The note gives D with its SE, the protocol as read and the
regime in words. Read `regime` before `D`: at 1 (FRAME-LIMITED) the recovery
was over within the first frame interval and D is not a measurement; at 2 it
was not determined. See **Reading the numbers** and **The regime** below.

## In detail

**Three modes.**

- **movie** (the default on an XY×T item) — the *spatiotemporal* fit. A
  parametric initial deficit of the chosen geometry — centre, size, depth —
  is propagated to every post frame by the diffusion kernel and compared with
  the data over a box × frames. Fitted: D (or Dxx, Dyy, Dxy), the immobile
  fraction, the fade, the depth, the centre, the size (a disk's edge, a strip's
  direction) and, with *binding*, kon\* and koff through the reaction–diffusion
  engine. Because every frame's spatial profile carries σ²(t) = σ0² + 2Dt, this
  fit determines D even when the frame time is many τ_D (measured on synthetic
  movies: D held to a frame time of 10 τ_D from six frames). It also gives the
  **model and residual movies** — the judge of whether the tensor or binding
  was needed.
- **curve** — the bleach region's mean (or a trace item) through the classic
  recovery-curve equation of the geometry *used*: a Gaussian spot read over a
  disk, Axelrod, Soumpasis (a uniform disk), the uniform or Gaussian strip,
  Sprague (a disk with binding), or a single exponential (the reaction-
  dominant case). The curve alone does not choose the geometry — a strip form
  fits a disk's curve as well with another D (measured) — so the equation and
  the size must be the experiment's. A trace item needs the size typed.
- **map** — the 1.2.0 per-pixel one- or two-exponential fit to F0 = the first
  post frame (one item, `<name>_frap`: mobile_frac, t_half, tau1, tau2, F_inf,
  bleach_depth per pixel; image or point-table data, not photons), kept as a
  diagnostic: at a spot's centre the deficit decays as
  1/(1 + 2t/τ_D), not e^{−t/τ}; pixels outside the spot are noise; a fade
  drives τ to 0. A recorded 1.2.0 step re-derives here unchanged.

**The protocol — the covered bleach interval.** The bleach and a detector-
protection interval after it are a *covered* phase: the physics runs on, the
observation starts later. Set the **last pre frame** and the **first post
frame** (the recording says `pre_frames`, how many frames are pre, and
`bleach_frame`, the first post frame); the frames between them (the bleach
frame, a dark frame) are dropped, and the model's clock carries the **bleach
duration** and the **gap** between the last pre frame and the first post frame
(the gap is what the covered slot implies less the bleach duration, or a value
you type). In the dialog the two are one range row, **Bleach: last pre – first
post**, as the frames' times on the recovery plot (s). Its **A** is *Detect*:
it reads the drop in the bleach region's trace (the whole image without one)
and skips dark or saturated frames after it, and does so again whenever the
bleach region or the item changes while A is on — on for a fresh item, off for
a recording (whose frames are explicit). Untick A to type the times (the
nearest frames are taken), or press **P** and drag across the drop on the
recovery plot from the last pre frame to the first post frame. When the wizard
stored Pre and Post as two series, choose the Pre item as the **pre item**:
all its frames are pre (the row's start is fixed at its last, A off) and this
item is post from the row's end.

**Regions and their roles.** In the dialog's table give each ROI a role:

- **bleach** — seeds the geometry (an ellipse → a disk's radius or a spot's
  σ, a rectangle → a rect, a line → a strip's direction, any shape → its
  centroid and equivalent radius) and reads the recovery curve. Without one
  the first post frame's deficit peak seeds the fit and the fitted footprint
  reads the curve.
- **background** — its mean per frame is subtracted from every pixel (camera
  offset, autofluorescence); its scatter is the noise when there are fewer
  than two pre frames.
- **reference** — unbleached signal whose decay is the acquisition fade; the
  fade is then held rather than fitted.

**Output.** `<name>_frap` — the summary planes: D, D_se, Dxx, Dyy, Dxy,
D_max, D_min, theta_deg, imm, imm_se, k_fade, scale, depth, size, edge,
cx_um, cy_um, angle_deg, kon, koff, kon_se, koff_se, tau_D, t_half,
chi2_red, dof, iters, n_informative, regime, n_pre, n_post, gap_s,
bleach_T_s, noise, n_region. `<name>_recovery` — the region's F/F_pre per
frame (pre, then post) with the model and the residual, and `t_s`, the
model's clock, so the pause between pre and post is kept. Its T axis has the
item's frame time; on an item with none it has no step *(2.0.4; it said 1000 ms
a frame)*, and `t_s` counts the 1 s a frame the model then reads. In movie mode
`<name>_fit` and `<name>_resid` — the model and the residual over the box ×
frames on the input's own axes (NaN outside). The result's **note** says the
protocol as read, the seed, what was fitted, and the regime in words.

**Reading the numbers.** `chi2_red` is against the noise (1 = the model fits
to the noise; compare isotropic vs tensor, free vs binding on the same data).
`D_se` is the fit's own standard error. `tau_D` is the geometry's diffusion
time (σ²/D for a spot or strip, w²/4D for a disk); `t_half` the time to half
recovery of the mobile part on the geometry's curve equation. `imm` is the
immobile fraction of the bleached population, `k_fade` the acquisition fade
(1/s), `depth` the bleach depth at the bleach end. A disk fit that runs to
the iteration cap with `edge` at 0 has found a sharp bleach edge (the fit
keeps testing that bound) — its D is determined all the same, read D_se. A
bleach lasting a good fraction of τ_D broadens the deficit while it runs and
biases D up (measured: +17 % at a bleach of 0.6 τ_D) — keep the bleach short
against the recovery.

**The regime** (`regime`; the note says it in words): **0** D determined;
**1 FRAME-LIMITED** — fewer than three post frames show a deficit above three
times the noise of the region mean (counted from the first post frame): the
recovery was over within the first frame interval, D and its SE are what
those frames allow and not a measurement — record faster, or bleach wider;
**2 not determined** — no convergence, D on its bound, or SE(D) ≥ D. The
Leica wizard test file in `sample_data` (a 1 µm spot recovering within its
1.6 s frame) reads FRAME-LIMITED, which is the truth about it.

**Dialog.** Left: the mode and the geometry; the protocol (the bleach row —
last pre – first post, A = Detect, P a drag across the drop — the pre item,
the bleach duration and the gap, the frame time); the regions with their roles and the draw buttons; the fit options
(size, D₀, what is fitted, the tensor, binding, the box, the frame step).
Right: the bleach region's F/F_pre per frame with the pre (grey), covered
(red) and post (amber) bands and the recovery-curve equation fitted through
the op's own core — an indication with its SE (measured: D within its SE at
any drawn radius). **Calculate** runs the real spatiotemporal fit and shows
the summary, the recovery curve and the residual movie in the pane;
**Apply** keeps it. `Copy parameters` records the roles by the ROIs'
geometry, so a recording restores on a copy of the item.

**Batch / parameters.** `mode`, `geometry`, `curve_model`, `pre_frames`,
`bleach_frame`, `pre_item`, `bleach_T`, `gap`, `time_scale`, `bleach_roi`,
`background_roi`, `reference_roi` (serialised ROIs), `size`, `read_size`,
`D0`, `fit_shape`, `fit_centre`, `fit_depth`, `fit_imm`, `fit_fade`, `aniso`,
`binding`, `kon0`, `koff0`, `box`, `frame_step`, `max_iter`, `channel`,
`plane`, `column`, `n_exp` — each documented in the op's help (F1 in the
dialog). SPC items are read as photon counts per pixel per frame (movie and
curve mode).

<!-- examples:begin FRAP -->
## Worked examples on the template data kit: FRAP

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f09_frap.fimas`, item `frap_movie`** (a spot-bleach FRAP movie: free diffusion with an immobile fraction and slow acquisition fading)

```json
{"pre_frames":4,"bleach_frame":4,"gap":0.2}
```

the spatiotemporal fit of a spot bleach: D (um^2/s) and the immobile fraction. It returns: the first value of the plane `D` = 1 (within 0.2); the first value of the plane `imm` = 0.3 (within 0.06).

<!-- examples:end FRAP -->










**A missing sample** (NaN — Align's band, a bad frame) is left out *(2.0.3)*: the background region's offset is
its mean over the pixels each frame measured (a frame that measured none of it is bridged from the frames beside, and
the note counts them; a region that measured nothing in any frame is refused with that reason), the recovery curve's frames and its pre-bleach level are over the measured pixels (a frame the
region measured nowhere is missing in `_recovery`), the noise reads the measured frame-to-frame differences, the
movie fit and the curve fit fit the measured samples and leave the rest out of their residuals (each needs 3 post
frames that measured something), and the bleach guess reads each pixel's measured pre-bleach level and its first
measured post frame (a bad first frame after the bleach no longer leaves the guess at its defaults). The map fits each
pixel over its measured post frames; a pixel whose first post frame — the curve's anchor — is missing, or whose fit
fails, is missing in the map and the note counts them (until 2.0.3 it held the fit's starting values: τ = a third of
the record); a first post frame missing at every pixel is refused — set `bleach_frame` to the frame after it.

<!-- parameters:begin FRAP -->
## Parameter reference: FRAP 2.0.4

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `D0` | number | `1.0` |  | The starting D (um^2/s) of the fit; px^2/s on an item with no pixel size |
| `aniso` | boolean | `false` |  | movie: the diffusion tensor Dxx, Dyy, Dxy instead of one D (the residual movie says whether it was needed) |
| `background_roi` | object | none |  | A BACKGROUND region: its mean per frame is subtracted from every pixel (camera offset, autofluorescence); its scatter is the noise when the pre frames cannot give it |
| `binding` | boolean | `false` |  | Binding to immobile sites: kon* and koff fitted (movie: through the reaction-diffusion engine; curve: Sprague's disk model). Slower |
| `bleach_T` | number | `0.0` |  | How long the bleach took (s); the model's clock carries it between the last pre and the first post frame |
| `bleach_frame` | integer | `5` |  | The first post-bleach frame. Frames from pre_frames up to it are the COVERED bleach / detector-protection interval and are dropped |
| `bleach_roi` | object | none |  | The BLEACH region (a serialised ROI): seeds the geometry's centre, size and direction; its mean is the recovery curve. Absent: the deficit's peak in the first post frame |
| `box` | integer | `0` |  | movie: the fitted box's half-size around the centre (px); 0 = four times the bleach size, at least 8 |
| `channel` | integer | `0` |  | The channel read |
| `column` | integer | `-2` |  | A non-temporal inner axis: -2 auto (parameter -> plane 0, TCSPC -> sum), -1 sum, >= 0 that plane |
| `curve_model` | string | `"auto"` | `auto`, `spot`, `axelrod`, `disk`, `strip`, `gauss_strip`, `binding`, `exponential` | curve mode: the equation. auto follows the geometry (spot -> a Gaussian spot read over a disk, disk -> Soumpasis or Sprague with binding, strip -> a Gaussian strip) |
| `fit_centre` | boolean | `true` |  | movie: fit the centre |
| `fit_depth` | boolean | `true` |  | movie: fit the bleach depth |
| `fit_fade` | boolean | `true` |  | Fit the acquisition fade rate (1/s) — ignored when a reference region gives it |
| `fit_imm` | boolean | `true` |  | Fit the immobile fraction of the bleached population |
| `fit_shape` | boolean | `true` |  | movie: fit the size (and a disk's edge, a strip's direction) — off holds the seed |
| `frame_step` | integer | `0` |  | movie: fit every n-th post frame; 0 = every frame, or every second one with binding |
| `gap` | number | `-1` |  | s from the bleach END to the first post frame (the detector-protection interval). -1: what the covered frames imply — their slot less bleach_T (0 with a pre item) |
| `geometry` | string | `"spot"` | `spot`, `disk`, `strip`, `rect` | The bleach geometry: a Gaussian spot (a point / laser spot), a uniform disk with a soft edge (an area), a Gaussian strip (a line), a rectangle |
| `koff0` | number | `1.0` |  | binding: the starting koff (1/s) |
| `kon0` | number | `1.0` |  | binding: the starting kon* (1/s) |
| `max_iter` | integer | `60` |  | The fit's iteration cap |
| `mode` | string | `"movie"` | `movie`, `curve`, `map` | movie: the spatiotemporal fit of the bleach propagated by diffusion over the box x frames. curve: the bleach region's mean (or a trace item) through the recovery-curve equation of the geometry. map: the 1.2.0 per-pixel exponential (a diagnostic) |
| `n_exp` | integer | `2` | `1`, `2` | map mode: 1- or 2-exponential per pixel (1.2.0) |
| `plane` | integer | `0` |  | The Z plane read |
| `pre_frames` | integer | `5` |  | How many frames at the start are pre-bleach (the reference level and the fade's pre slope); 0 with a pre item |
| `pre_item` | integer | `-1` |  | ItemID of a separate pre-bleach series of the same XY (the Leica FRAP wizard's Pre); all its frames are pre and this item is then post from bleach_frame (0) |
| `read_size` | number | `0.0` |  | curve mode: the observation region's radius / half-width (um) for the spot and strip equations; 0 = the bleach region's equivalent radius, or twice the size |
| `reference_roi` | object | none |  | A REFERENCE region of unbleached signal: the acquisition fade is measured on it (a line through ln F/F_pre) and held, instead of fitted |
| `size` | number | `0.0` |  | The bleach size in um (a spot's / strip's sigma, a disk's radius, a rect's half-width): 0 = from the bleach region or the first post frame. curve mode: the equation's size (needed for a trace item) |
| `time_scale` | number | `0.0` |  | ms per frame; 0 = the item's TEMPORAL axis (an uncalibrated item reads 1 s per frame, the note says so) |
<!-- parameters:end FRAP -->

<!-- speed:begin FRAP -->
## Speed and threads

**Uses the threads for part of its work** — the per-pixel map (`map`) is shared among the threads; the spatiotemporal fit and the recovery-curve fits run on one core.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end FRAP -->

## Design & implementation

*(2.0.0, §3.6 increment 51b, 2026-09-26; the model library is 51a; 2.0.4, Stage 4 increment 180, 2026-12-10)*

**Purpose.** The FRAP analyser on the model library `math/frap.h`: the
spatiotemporal fit (`fit_spatiotemporal`), the recovery-curve fit
(`fit_curve`), the geometries, the simulator the tests run on. The op adds no
mathematics; its glue — the protocol, the ROI roles, the seed from a ROI, the
equation per geometry, the region curve, the noise, the regime — is one
header, `ops/frap_protocol.h`, shared with the dialog so the live readout is
what Apply writes.

**Why 1.2.0 was replaced.** Measured on a simulated spot (survey 51): the
per-pixel exponential read the centre's mobile fraction 0.63 for 0.70 and τ →
0 under an 18 % fade; a pixel 9 µm from the spot read mobile −192 000 (F0 is
one noisy sample). The deficit at a spot's centre is 1/(1 + 2t/τ_D), not an
exponential. Kept as `map` for the record and for what a recorded 1.2.0 step
re-derives.

**The protocol.** `ops::frapp::resolve`: pre = [0, pre_frames), covered =
[pre_frames, bleach_frame), post = [bleach_frame, nf); the covered frames are
dropped from the Movie the library fits; the library's clock puts the first
post frame at bleach_T + gap after the last pre interval, so with a covered
slot of n frames gap = n·dt − bleach_T. A pre item supplies the pre frames
(same XY; the input is then all post). The time base is the TEMPORAL axis in
ms (`time_scale` overrides), no longer `datainfo.frame_time_s`.

**The seed.** `guess_bleach` (the deficit's peak in the first post frame, its
moments) for everything; the bleach ROI's geometry over it (`seed_from_roi`);
`size` over both. The guess reads the relative deficit only where there is
signal — pre above a tenth of the field's median — and clamps it to ±1: a dark
background (a camera offset taken out) had read deficits of ±3 and became "the
peak" (measured: D 0 / 6 / 10 000 from that start). A seed narrower than the first frame's deficit can land the
fit in the D = 0 / immobile = 1 corner (measured: σ 0.45 for a first-frame
width 0.63); the op detects the bound hit and refits from the first-frame
guess, keeping the lower cost. The library gained a *polish* (restarts from
the solution with fresh damping while the cost falls): a seed 2 px off the
centre had left the LM 1.6 SE short of the minimum after 6 iterations.

**The noise and the regime.** σ per pixel from the frame-to-frame differences
over the pre frames of the bleach region (the field without one); the
background or reference region over all frames when the pre frames cannot
give it. `chi2_red` = the fit's residual variance / σ². `n_informative`
counts the post frames whose region deficit exceeds 3 σ_mean from the first
post frame up to the first one below it (a 2 σ count over all frames picked
up chance frames on a recovered movie). Regime 1 when fewer than 3; 2 when
the fit failed, D sits on its bound or SE(D) ≥ D.

**Measured (sandbox, 128² movies, 6 % noise).** movie mode: D / imm / fade
within 7 % / 0.01 / 0.0002 for spot, disk and strip; the cost 0.07–1.4 s for
the closed-form spot / strip, 0.5–5 s for the disk (the engine), 4–20 s with
binding (frame_step 2 by default); the tensor 0.3 s (D_max 1.86 / D_min 0.55 /
θ 31.7° for 2 / 0.5 / 30°). The curve mode on a region mean: D within its SE
at every drawn radius (0.6–2.5 µm). A `kon` seed leaking into a non-binding
fit (a library trap, fixed in 51b) had cost 79 s and D_max 6.1.

**Outputs.** `_frap` a parameter axis of 35 planes; `_recovery` T × {t_s,
data, model, resid}; `_fit` / `_resid` the input's XY + T with the box × the
fitted frames filled. `finish_op_multi`; the note; SPC through
`spc_counts_grid` (keep_temporal). `canApply`: > 3 frames, ND / SPC / scatter.

**Tests.** `tests/core/test_frap.cpp` (15 since 2.0.4), all through the op: on
`frap::simulate` movies spot / disk / strip, the covered interval in-item and
the pre item, the tensor, binding, curve on a trace and on a region, the ROI
roles (seed, background offset, held fade), SPC == ND, the frame-limited
regime, the 1.2.0 legacy path, describe / help (the 11 of 2.0.0, ~4 s); then
the cancelled fit (2.0.1) and a movie with no signal before the bleach,
refused with the reason; the Batch window's form (2.0.2, 167); the pixel-size rule, a non-square refusal,
`_recovery` without a frame time and the shared source's refusal (2.0.4). `tests/core/test_frap_models.cpp` (11) covers the
library, including the kon-seed guard and a guess that ignores pixels without
signal.

**2.0.4 (Stage 4 increment 180, 2026-12-10, A.4 #6): one pixel-size rule, the shared source, `_recovery`'s
clock.** The pixel size is `frapp::plane_scale_of`, the rule of DiffusionMap, FluxMap and their dialogs (the
review of 172, L4): µm only where both spatial axes have a step. Until 2.0.3 the op read x's step for both
axes, so a y-only item was fitted in px but its note said um^2/s, and an x-only item read y in µm. Now: both axes →
µm (two steps within `kSquareTol`, 1 %, are one size, their geometric mean); none or one → px on both, `D` in
px^2/s, and a note line says which; two steps further apart are refused (`build_movie`: "the pixels are not
square"), since the model's `Movie::dx` is one size. The dialog's live curve reads the same rule, and its status
line gives px²/s on such an item. The item's grid comes from the shared `GridSource` (`op_plugin_helpers.h`; the
plan's F§2, the reuse rule): FRAP's own copy dropped the reason a photon table with no scan dimensions is refused.
`_recovery`'s T axis (and the fallback T of `_fit` / `_resid`) has step 0 when the item has no frame time (the
review of 168, L5, as `output_time_axis` for DiffusionMap and FluxMap); it said 1000 ms a frame. Finite movies with
square pixels: the numbers are unchanged (`MovieSpotDiskStrip` and the other 14 tests as before). New test:
`OnePixelSizeRuleAndNoFrameTime`. Found by it: on an item with no pixel size, `D0`'s default (1, then px²/s) is 1/44 of
the test movie's D (0.15 µm pixels) and the fit lands in the D = 0 / immobile = 1 corner (D 10.7 px²/s, imm 1);
the corner refit restarts the bleach, not D. Pre-existing for items with no pixel size; the help and the note now say
to give D0 in px²/s. A data-driven D seed is a proposal, not built. The plan's "working memory 5.6 ×" was not taken up in this pass (see the record).

**2.0.3 (Stage 4 increment 149b3, 2026-11-04): a missing sample is left out** (Kai's ruling of 2026-11-02). One
missing pixel of the read region in a pre frame made the pre level NaN and the op refused the movie ("no signal
before the bleach"); one in the background region made that frame's offset — and so the frame — NaN; the fits'
residuals took the NaN and failed (before 149b2 they reported the seed D0). Now: `region_curve` per frame over the
measured pixels, `pre_noise` / `region_noise_all_frames` over the measured differences, `informative_frames` steps
over a missing frame, `guess_bleach` on `pre_level` (each pixel's measured pre frames; shared with the movie fit and
the plugin's region model) with its median and its 5 × 5 / 3 × 3 windows over the measured pixels (scaled), and
`fit_spatiotemporal` / `fit_curve` fit the measured samples (`dof` counts them). The map compacts each pixel's
measured post frames, needs its first post frame and at least 5, and writes NaN where the fit is not `ok`. Finite
movies: identical to 2.0.2 to the bit (the record's sweep: the movie, curve, map and disk recipes).

**2.0.1 (increment 72, 2026-10-07): the fit can be cancelled.** The
spatio-temporal fit asks its caller whether to stop at every evaluation of the
model (`SpatioFitOptions::cancelled`; the engine throws `FitCancelled`, the
operation gives nothing). Until then Cancel did nothing before the fit was
over. Found from the suite's cancel sweep, which runs an operation that
finishes regardless a second time to compare: FRAP on the kit's 600-frame
`event_movie` (a movie with no bleach in it: 43 s a fit in the sandbox) was two
thirds of that sweep's time. `FRAP.ACancelledFitStopsAndGivesNothing` cancels
at the start, after three evaluations, half way and two before the end.
*Not changed:* that fit still takes those 43 s when it is not cancelled, on a
movie where "0 post frames show a deficit" — whether FRAP should stop before
fitting such a movie is an analysis decision (open question 35).

**Carried.** The LIF loader's bleach-ROI metadata (`Block_FRAP_ROI_List`)
into the item's datainfo as the bleach region; a real recording with tens of
post frames; the 3-D kernel; hopping as an anomalous exponent.

**A frame count written as text** *(0.9.115)*: `pre_frames` and `bleach_frame` are read as numbers only, and one not read takes the other's value (5 when neither is given; `bleach_frame` 0 with a pre item) — so the note of a step holding one as text says that, not the schema's 5 (`text_default_words`; until 0.9.115 it said 5, which was not what ran when the other was set).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
