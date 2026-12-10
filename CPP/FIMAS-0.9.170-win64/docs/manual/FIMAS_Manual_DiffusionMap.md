# Diffusion map (DiffusionMap)

*Operation `DiffusionMap` 3.0.0 (§3.6 increment 52, 2026-09-27: the local diffusion
TENSOR and diffusive FLUX for the vector-field display; the 2.0.0 scalar estimator is
gone — it could not survive photon noise, see the design section). The dialog on the
analyser frame and the vector-field display (the arrows): increment 52b, 2026-09-28 —
the display is described in its own manual, [the vector-field layer](FIMAS_Manual_VectorLayer.md). 3.1.0
(§3.10 increment 108g, 2026-10-21): `outputs`, the map's planes kept — all 19 by default.
3.1.1 (Stage 4 increment 149b4, 2026-11-07): a missing sample is left out. 3.1.2 (Stage 4
increment 166, A.4, 2026-12-09): the units each axis on its own (µm²/frame for an item with a pixel size and no
frame time, where px²/frame was written); no tensor where the noise correction failed — the uncorrected isotropic
fit, quality 0, as the note and the help said (a tensor was solved uncorrected there and marked 2). 3.1.3 (Stage 4
increment 168, the review of 166): the output axes keep the item's own steps — none where it has no frame time or
pixel size (1000 ms a frame and a 1 µm pixel were written), and the note says `_difftensor`'s `t_s` is in frames there. 3.1.4 (Stage 4 increment 172, the review of 168): a pixel
size only where **both** axes have one — one axis alone (x 0, y 0.5 µm) mixed µm and px in one computation (D_max 39.5
for 50 px², θ 4° for 30°) or, written back with the other axis' step 0, drew the arrows and ellipses askew; such an
item now reads px on both axes and the note says so. With no frame time the times count frames from the item's
first (an axis origin of 500 ms read `t_s` 6.5 for frame 6) and `loss` is per frame; the output's time axis then
carries no origin — the note and `t_s` say which frames were analysed. 3.1.5 (Stage 4 increment 176, the review of
172, L1): a `time_scale` over an axis with no frame time does not make its origin a time (an origin of 500 ms with
`time_scale` 50 read `t_s` 0.8 for frame 6, not 0.3), and over an axis that has one the origin goes on the
`time_scale`'s clock (its frames times the `time_scale`).*

**What it does.** Reads, pixel by pixel and frame by frame, how a fluorescent
population is **spreading**: the local diffusion tensor (its fast and slow axes,
D_max and D_min at an angle θ) and the diffusive flux J = −D·∇c — where the
population is going. The result is a map over (X, Y, T) with the tensor, the flux
and their quality as planes, drawn as arrows (the flux) and ellipses (the tensor)
by the vector-field display; plus the region's pooled tensor per frame, the number
a paper quotes.

**When to use it.** A movie in which a population is redistributing by diffusion
and the question is *where the medium is directional* or *where the flow goes*:
a bleach deficit filling in (FRAP, over the whole cell, not just the spot), a
photoactivated / uncaged / injected / released population spreading on a static
background, a pattern relaxing. FRAP gives one D per bleach with a parametric
source model and PS Diffusion 2-D one tensor per point source — this op needs no
model of the source, only that the diffusion equation holds locally, and gives a
map. Its flux is the *diffusive* flux; for advective flow (a wave, a front moving)
use FluxMap (optical flow).

## At a glance

**What it is for.** DiffusionMap reads from a movie how a fluorescent
population is spreading: the local diffusion tensor and the diffusive flux J =
−D·∇c, as a map over (X, Y, T), plus the region's pooled tensor per frame. It
reads dense movies, photon (SPC) data as photon counts, and scatter data.

**When to use it — and when not.** Use it when a population is redistributing
by diffusion and no model of the source is wanted. `FRAP` gives one D per
bleach with a source model, and `PSDiffusion2D` one tensor per point source. A
moving pattern breaks the model: a translating structure or a wave front reads
as a false D, so use `FluxMap` for it. The operation refuses an image smaller
than 3 × 3, a movie in which no frame has a full time window for the given
`t_start` and `wt`, and `baseline: subtract` or `ratio` with `t_start` below 1.

**Choosing the parameters.** `baseline` follows the experiment and is not
optional on a structured cell: `ratio` for a bleach, `subtract` for an added
population (release, activation, injection), `none` only on a flat background.
`t_start` is the first post-bleach or post-onset frame; the dialog's *Detect*
finds it. `sigma_s` is the scale the movie is read through: 2 px for features
of 4 px and up; larger steadies the noise and smooths the map. `tensor_window`
sets the map's resolution. Give a `reference_roi` when the acquisition fades,
and a `loss` rate when the population is taken up or cleared. The rest are in
the *Parameter reference* below.

**What you get, and how to read it.** Two items. `<name>_diffmap` holds the
planes listed under **Output** below — all 19, or those `outputs` keeps; D is in µm²/s when the item is calibrated
in space and time; with no frame time it is per frame (µm²/frame, px²/frame with
no pixel size either), as the dialog's readout says (px²/s with a frame time and
no pixel size). The result's note says the same, and which scale the item lacks.
Until 3.1.2 it wrote px²/frame whenever either was missing, though D was computed
with the pixel size: a pixel-calibrated item's D was µm²/frame all the same.
`<name>_difftensor` is the region's pooled tensor per frame: quote this, not a
pixel. Three readings go wrong. Where the note gives a time scale under 10
frames, the frames do not resolve the change: read D_iso with care and the
tensor not at all. `aniso` is biased upward by noise; read it only where
`aniso_stat` is significant (9.21 = 1 %). `quality` below 2 means there is no
tensor there and the isotropic fit stands: 1, the tensor was not identifiable; 0,
the noise correction failed — the curvature is at the noise, and that fit is
uncorrected.

## In detail

**A missing sample** (NaN — Align's uncovered band, a bad frame, a Detrend hole) is
left out *(3.1.1)*: for the filters a missing sample is replaced by the local
quadratic fit of the measured samples around it — the derivative kernels' own model,
exact on a quadratic — within about 0.85 σ_s of a measured sample (farther into a gap
it stays missing, and an output whose window reaches it is that fit over the taps it
measured, so every measured pixel has its derivatives), the time derivative is the
slope over the frames a pixel measured, the noise variance beside a missing frame
reads the two frames there; a pixel missing in a frame is no sample of any window in
that frame and has no map value there; the baseline is
each pixel's mean over the pre frames it measured, the reference region's mean per
frame is over the pixels it measured (a frame it measured nothing of is bridged
from its neighbours, as in dF_R and FRAP; a region that measured nothing in any
frame is refused with the reason); the map is missing, not 0, where an estimate is
not a number. The note counts the missing samples. Until 3.1.1 a missing sample was
read as **0** before the filters: a hole of 0 in a bright cloud bent every derivative
within 3.5 σ_s of it (D_iso 2.5 for 1 beside one missing pixel, measured), a missing
frame read as a frame of 0 gave a huge ∂ₜc, the baseline and the reference mean
read low. Data with no missing sample give the same result to the bit.

**Output.** `_diffmap`: X × Y × [Z] × T × [C] × PARAMETER with the planes

| plane | meaning |
|---|---|
| Dxx, Dyy, Dxy | the tensor (µm²/s when calibrated in space and time; per frame with no frame time: µm²/frame, px²/frame with no pixel size either) |
| D_max, D_min, theta_deg | its eigen-form: the fast and slow coefficients and the fast axis from +x |
| D_iso ± D_iso_se | the one-D fit of the same window — what an isotropic analysis sees, a curvature-weighted mean between D_min and D_max |
| aniso | (D_max − D_min) / (D_max + D_min): 0 isotropic. Biased upward by noise (a positive quantity) — read it where aniso_stat is significant |
| aniso_stat | the χ²(2) statistic of the anisotropy, calibrated for the correlation between neighbouring samples (9.21 = 1 %, 5.99 = 5 %) |
| Jx, Jy, J_mag | the flux of the signal, J = −D·∇c (per µm per s, in the signal's units; per px, per frame where the item lacks the scale) |
| vx, vy, v_mag | J / c — a velocity in µm/s (px, frames where the item lacks the scale) comparable across the field (0 where c is at the noise); the dialog offers this normalisation for fields with large intensity differences |
| t_scale | the local time scale |c / ∂ₜc| in frames — the temporal regime, see below |
| quality | 2 the tensor (identifiable, noise-corrected) · 1 isotropic only · 0 the noise correction failed, or no fit at all where D is NaN (the curvature is at the noise): the uncorrected isotropic fit, no tensor — until 3.1.2 a tensor was solved uncorrected there and marked 2 |
| c_s | the smoothed diffusing quantity (the background for the arrows) |

and `_difftensor`: the region-pooled tensor per frame on a T axis (t_s, Dxx, Dyy,
Dxy, D_iso ± SE, D_max, D_min, theta_deg, aniso, aniso_stat, n, quality, the median
t_scale). The map is NaN only outside the analysis — outside the ROI and where the
baseline (or the smoothed signal) is below `bg_threshold`; inside it, where the
tensor is not identifiable the isotropic fit stands and quality says so.

**Fewer planes (`outputs`, 3.1.0).** The map holds 4 bytes a plane per pixel per
analysed frame, so all 19 planes are 19 times a 32-bit movie: a 512 × 512 movie of
3 000 frames makes a map of about 56 GB. `outputs` names the planes to keep, in the
order given; empty (the default) keeps all 19. Keep what the analysis needs: the
arrows read `Jx`, `Jy` (J) or `vx`, `vy` (v), their mask `D_iso` and `D_iso_se`,
the Tensor view `Dxx`, `Dyy`, `Dxy`, `D_iso`, with `aniso_stat` for where the
anisotropy is significant. Those ten and `c_s` (the backdrop) are the dialog's
*Arrows + tensor*: 11 of 19 planes, 58 % of the map. `D_max`, `D_min`, `theta_deg`, `aniso`, `J_mag`
and `v_mag` follow from the others. Every plane is still computed; only the kept
ones are stored, and `_difftensor` is always whole. A plane left out is simply not
there: the display draws what the item has (no arrows without a J or v pair, no
mask without D_iso and its SE, no Tensor view without the tensor). An unknown name
fails with the list of planes. A map over the per-item limit (Settings ▸ Loading),
or one the memory refuses, fails before the analysis, saying how large it would be
and naming this setting. One larger than the free memory that the system can still
take is made, and the system pages: the dialog's size line, which counts the two
working copies of the movie too, turns red before that. The note always gives the
map's size and the planes kept. **A step that reads the map by plane NUMBER**
(`column` of a later analyser: −2 takes plane 0) reads a different plane once
`outputs` changes the planes; name the plane's position in the kept list.

**Parameters.**

- **sigma_s** (px, 2) — the scale the movie is read through (a Gaussian). 2 for
  features of 4 px and up; larger steadies the noise and smooths the map.
- **wt** (frames, 2) — frames each side for the time derivative.
- **tensor_window** (px, 6) — the half-size of the window whose samples give one
  pixel's tensor (with the frame's temporal neighbours): the map's resolution.
- **t_start** (0) — the first frame of the diffusing regime (the first post-bleach
  / post-onset frame). Frames before it are the baseline and never enter a window.
- **baseline** (none / subtract / ratio) — the diffusing quantity. **ratio** =
  F/F_base − 1 for a bleach (the deficit is a fraction of the local population);
  **subtract** = F − F_base for an added population (release, activation,
  injection); **none** only on a flat background. F_base is the mean of the frames
  before t_start, per pixel.
- **reference_roi** — a region of unperturbed signal: the movie is divided by its
  mean per frame (relative to the baseline) so the acquisition fade does not read
  as a loss.
- **loss** (1/s, 0) — a first-order loss of the population (uptake, clearance,
  unbinding) put into the equation.
- **iso** — one isotropic D per pixel instead of the tensor.
- **bg_threshold** (10) — pixels whose baseline (or smoothed signal) is below it
  are outside the analysis. **rois** — the regions analysed. **column**,
  **time_scale** as the other analysers.
- **outputs** (all 19) — the map's planes kept, above.

**Tips.** Pick the baseline to match the experiment — it is not optional on a
structured cell (measured: a bleach on a cell reads D 1.02 with ratio, 0.60 with
subtract, 0.01 raw; an added cloud on a structured background 1.84 with subtract,
0.50 with ratio — truth 1.0 / 2.0). Look at the note's temporal regime before
believing a tensor: a time scale under 10 frames means the frames do not resolve
the change between them. Read the anisotropy through its statistic, not the
index. Quote the pooled tensor of a region, not a pixel. **A moving pattern breaks
the model:** advection is not diffusion, and a translating structure or a wave front
reads as a confident-looking FALSE D (measured 2026-09-28: 0.8–3.1 µm²/s for a blob
translating at 1.1 µm/s and a front moving at 2 µm/s, with no diffusion at all),
or every pixel is masked — use [FluxMap](FIMAS_Manual_FluxMap.md) for a pattern
that moves (`claude/stage3-6-fluxmap-vs-diffusionmap.md`).

**The dialog.** Left: the **scales** (σ_s, the time window, the tensor window, with
their µm and s equivalents), the **protocol** (t_start with **Detect** — the largest
one-frame step in the region's mean: a fall for ratio, a rise for subtract, either
for none; after a fall, dark or saturated frames are skipped, the rule FRAP uses —
the baseline, a reference region, the background level), the **kinetics** (loss,
iso) and **where** (the analysis region; the inner axis of a decay or parameter
item; the frame time). Right, **live**: the chosen region's pooled tensor per frame
— D_iso, D_max and D_min over time, with a line saying D_iso ± SE, D_max / D_min,
in how many frames the anisotropy is significant (and θ there), and whether the
frames resolve the time scale. It is computed by the op itself on a crop around the
region (the crop's margin covers the derivative filters), so these are the numbers
Apply puts in `_difftensor`, bit for bit — only the time-scale median is sampled
differently and shown as ≈. Without a region the whole image is shown live when it
is small (≤ 400 000 pixel-frames); a larger one is left to Calculate. **Calculate**
shows the map in the pane on the **c_s** plane (the diffusing signal — the backdrop
the arrows read best over; pick another plane in the toolbar) with the **flux
arrows** on, the Frame slider walking the movie; the Vectors row under the toolbar
is the layer's control (J or v, the mask, the arrow length, the cell, **Tensor**).
Apply puts `_diffmap` and `_difftensor` in the tree; the main viewer draws the
arrows of a `_diffmap` by itself (its Vectors section). **Output** (3.1.0), under
*Where*: a box per plane, all ticked; **All** and **Arrows + tensor** (the ten planes
the display reads, and `c_s`); and a line with the map's size at these settings — the planes ×
the image × the analysed frames — and the two working copies of the movie the op
holds while it runs, against the free memory: red when together they are more than
is free, or the map is over the per-item limit. The step names `outputs` only when planes are
left out.

**Reading the arrows.** An arrow is the mean flux of a cell of pixels, drawn at the
centroid of the pixels it averages, pointing where the population goes (into a
bleach, out of a release). The **mask** (on by default) hides the cells where the
local tensor is not measured — away from the moving population the direction is
noise, and without it 40–60 % of a local experiment's arrows point at random. The
length is scaled per frame (the frame's 95th percentile = 0.9 cell, capped at 1.5
cells) so the direction stays readable as the flux decays; the magnitude is the
`J_mag` / `v_mag` plane, and the legend says what one cell stands for. **Tensor**
draws the diffusion tensor of the current frame (not live): the ellipse √D_max ×
√D_min at θ where the anisotropy is significant, a dimmed circle of √D_iso
elsewhere.

<!-- examples:begin DiffusionMap -->
## Worked examples on the template data kit: DiffusionMap

No worked example on the kit yet.

<!-- examples:end DiffusionMap -->










<!-- parameters:begin DiffusionMap -->
## Parameter reference: DiffusionMap 3.1.5

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `baseline` | string | `"none"` | `none`, `subtract`, `ratio` | The diffusing quantity: none = the movie itself (a flat background only); subtract = F - F_base (an added population: release, activation, injection); ratio = F/F_base - 1 (a bleach deficit, a fraction of the local population). F_base = the mean of the frames before t_start per pixel |
| `bg_threshold` | number | `10` |  | Pixels whose baseline (or, without one, whose smoothed signal) is below this are outside the analysis |
| `column` | integer | `-2` |  | A non-temporal inner axis: -2 auto (parameter -> plane 0, TCSPC -> sum), -1 sum, >= 0 that plane |
| `iso` | boolean | `false` |  | Fit one isotropic D per pixel instead of the tensor (the tensor planes then repeat it) |
| `loss` | number | `0.0` |  | A first-order loss of the diffusing population (1/s: uptake, clearance, unbinding; 1/frame on an item with no frame time) put into the equation: dc/dt + loss c = div(D grad c) |
| `outputs` | array of string | `[]` | `Dxx`, `Dyy`, `Dxy`, `D_iso`, `D_iso_se`, `D_max`, `D_min`, `theta_deg`, `aniso`, `aniso_stat`, `Jx`, `Jy`, `J_mag`, `vx`, `vy`, `v_mag`, `t_scale`, `quality`, `c_s` | The _diffmap planes kept, in the order given; empty = all 19. The map holds 4 bytes a plane per pixel per analysed frame, so a large movie keeps what it needs: the arrows read Jx Jy (or vx vy), their mask D_iso D_iso_se, the Tensor view Dxx Dyy Dxy D_iso aniso_stat |
| `reference_roi` | object | none |  | A region of unperturbed signal (a serialised ROI): the movie is divided by its mean per frame, normalised to the baseline, so the acquisition fade does not read as a loss |
| `rois` | array | none |  | Regions to analyse (serialised ROIs); the map is NaN outside, and the pooled tensor is theirs. Absent: the whole image |
| `sigma_s` | number | `2.0` |  | The derivative scale (px): the Gaussian the movie is read through. 2 for features of 4 px and up; larger steadies the noise and smooths the map |
| `t_start` | integer | `0` |  | The first frame of the diffusing regime (the first post-bleach / post-onset frame). Frames before it are the baseline and never enter a window |
| `tensor_window` | integer | `6` |  | Half-size (px) of the window whose samples give one pixel's tensor (with the frame's neighbours in time); the map's resolution |
| `time_scale` | number | `0.0` |  | ms per frame; 0 = the item's TEMPORAL axis (an item with no frame time is read per frame; the note says so) |
| `wt` | integer | `2` |  | Frames each side for the time derivative (a quadratic in t over 2 wt + 1 frames) |
<!-- parameters:end DiffusionMap -->

<!-- speed:begin DiffusionMap -->
## Speed and threads

**Uses every compute thread** — the derivative filters, the window sums and the pixels' regressions are shared among the threads.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a 512 × 512 × 16 movie: 2.36 s on one thread, 0.89 s on 14 (2.7×; 0.85 s on 8 — the filters move memory more than they compute). On a workstation with 16 cores (32 hardware threads): 2.11 s on one thread, 0.62 s on 32 (3.4×; 0.68 s on 8).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end DiffusionMap -->

## Design & implementation

**The estimator (core `math/diffusion_estimate`).** With D locally uniform the
diffusion equation is one linear relation per sample, ∂ₜc = Dxx c_xx + 2Dxy c_xy +
Dyy c_yy; the window around a pixel (±tensor_window px × the neighbouring frames)
gives the three components by least squares, the eigen-decomposition the axes, and
Fick's law the flux. Two things make it honest on real data, both measured on
synthetic movies (the increment record, `claude/stage3-6-increment52-…`):

1. **Scale-space derivatives.** c_s, c_x, c_y, c_xx, c_yy, c_xy come from
   Gaussian-derivative filters at σ_s (the derivative kernels exact on
   quadratics), ∂ₜc from a quadratic in t over ±wt frames of the smoothed field. A
   Gaussian-smoothed field is itself an exact solution of the PDE, so the
   derivatives stay mutually consistent — no truncation bias. A local polynomial
   (Savitzky–Golay) instead reads an isotropic spot as D_max/D_min ≈ 1.35 on clean
   data (its truncation biases c_xx and c_yy differently across the spot and three
   free parameters absorb that as anisotropy); the 5-point stencil of 2.0.0
   regressed on itself collapsed to 0.02 for D 1.0 at 1 % noise (the noise in the
   regressor dilutes the slope), and its Tikhonov term pushed late frames to 0.
   *Missing samples (3.1.1).* The derivative kernels (i·g/Σi²g: a line's slope;
   (i² − m)·g: a quadratic's curvature) are the least-squares estimators of a local
   quadratic under the Gaussian weights, so `fill_missing` replaces, for the filters,
   each missing sample by that quadratic fitted to the measured samples around it
   (c ≈ a + b i + c j + d i² + e j² + f ij over the kernel's window, weights g_i g_j,
   one 6 × 6 solve per missing pixel): exact on a quadratic, like the full kernels,
   and the six planes stay one consistent set (a pass-by-pass refit of the separable
   filter was tried first: exact along the first pass, 1–3 % off along the second
   beside a hole, the second pass reading a row the hole had bent). A sample with
   under a fifth of the kernel's weight measured around it (`kFillFloor`) — about
   0.85 σ_s from the nearest measured sample: the two inner columns of a 3-px band
   at σ_s 2, not its far one — or an undetermined fit stays missing; an output whose
   window still reaches it is the same quadratic fitted at that output over the taps
   it measured (its b, c, 2d, 2e, f are cx, cy, cxx, cyy, cxy; cs = a + (d + e) m₂,
   the Gaussian mean of the fitted quadratic), so every measured pixel has its
   derivatives and only a missing sample beyond reach has none (the 149b4 review:
   the floor was a twentieth and an unfilled sample voided the measured pixels within
   R of it). A frame with nothing missing is found by one vectorised scan and takes
   the plain path: finite data keep their floats to the bit. The time derivative
   (uniform weights over ±wt frames) is the slope over the frames measured, at least
   wt + 1 of them. The filled value serves the filters only: a pixel whose own sample
   is missing in a frame is no regression sample of that frame (`FrameFields::raw`)
   and the map is missing there. **Beside a gap a derivative is one-sided and
   noisier**, as any unbiased estimate of a derivative at the edge of the measured
   region must be (measured on white noise, σ_s 2, a 3-px band: the first measured
   column's sd(cxx) 0.123 against 0.031 in the interior, sd(cx) 0.33 against 0.05 —
   ×4–7; the filled columns' own sd 1.75 and 0.82 for 1). The EIV constants are the
   full kernels', so the correction underestimates that noise within R of a gap and
   D reads low there (a per-pixel noise gain would fix it — Kai's call whether the
   map beside a band matters enough).
2. **Errors in variables.** The regressors are noisy; the filters' noise covariance
   (known from the kernels and a local noise-variance estimate — the second time
   difference of the raw frames, squared over 6, smoothed at σ_s) is subtracted from
   the normal matrix, so the slope is not diluted. Measured: a faint cloud (30
   counts on 800, shot noise) reads 1.07 corrected against 0.79 uncorrected.

The anisotropy statistic is a Wald χ²(2) on (Dxx − Dyy, Dxy), scaled by the
analytic effective-sample factor (spatial 4πσ_s², temporal 1 + 2ρ₁ of the
derivative kernel): 0–5 % false positives on an isotropic spot at a nominal 1 %,
72–100 % power on (2, 0.5). The tensor falls back to the isotropic fit when its
normal matrix is not identifiable, and that to the uncorrected fit when the
correction empties the denominator — never NaN inside the region. Where the
correction fails (the noise term takes 95 % or more of the Laplacian's power) no
tensor is solved (3.1.2): uncorrected, it would be biased to about 5 % of the
truth or less and dominated by the noise, as the uncorrected isotropic slope is —
which quality 0 marks (on the test spot's quality-0 pixels D_iso / truth has
median 0.001, half of them negative, a few up to 0.6; 3.1.1 wrote tensors there
with negative diffusivities, marked 2 — the review of 166). 3.1.1
solved it and marked it 2; on the test scenes of `test_diffusionmap` 0.01–19 %
of the pixels it called "tensor" were such (the spot 82 562 → 74 464 of 98 304
pixel-frames; the field 102 783 → 102 775), all at the population's edge where
the curvature is weakest; the core is unchanged.

**Measured (12-seed populations through the op, 64 × 64 at 0.2 µm, 0.05 s frames).**
A spot bleach in a (2, 0.5) medium at 30°, 1 % noise: D_max 2.06–2.16, D_min
0.48–0.51, θ 28.4–30.7°, D_iso 0.94–0.98; the pooled tensor 1.88–2.04 / 0.48–0.52 /
28.4–30.9°. An isotropic spot: aniso 0.02–0.05, flagged 0–4.6 %, D_iso 1.00–1.03
(shot noise: 0.08–0.17, 0.2–7 %, 0.97–1.06). A two-region field (1.0 / 0.25, an
isotropic random pattern relaxing, shot noise): 1.005–1.028 / 0.247–0.252, the
statistic flagging 5–11 % / ≤ 0.3 %. Cost ~1 s per 64 × 64 × 44 frames single-thread
(the rows run in parallel; about 7 times less since 0.9.5, below).

**The window sums (0.9.5, increment 107).** A pixel's tensor sums its window —
(2·tensor_window + 1)² samples of each of the frames around it, 507 at the
defaults — and the map summed every pixel's window afresh: ~8 µs a pixel per
frame, 2 MB/s on the laptop. Every sample's terms (14 numbers: the products of
the regressors and the variance) are now added once per frame — along x into
each pixel's row of the window, then the window's rows down — so a pixel costs
the same whatever the window. The six derivative filters of a frame run side by
side on the pool, and the smoothed plane of every frame is filtered alone (the
six were run for the one plane kept). 512 × 512 × 16 frames: 13.4 s → 1.8 s;
× 64 frames: 68 s → 8.6 s (two threads). The sums are the same sums added in
another order: of the 20–25 million values of the bench movies' maps, about ten
differ from 0.9.4's, each by one unit in the last digit of a float; the
tensor's quality, the counts and the pooled `_difftensor` are unchanged, and the
map is the same on any number of threads.

**Memory.** The map is 19 planes per pixel per analysed frame — 19 times a
32-bit movie, 38 times a 16-bit one (less t_start + wt frames at the start and wt at the end) — plus two
working copies of the movie: a 1 GB movie makes a map of about 19 GB. That is
the output, not working memory: keep fewer planes (`outputs`, 3.1.0: the arrows
and their mask need 4) and crop the movie to the region and the frames to be
analysed (the laptop's limit run, 0.9.1, stopped after 64 frames of 512 × 512 on
time — 31 s, holding 1.4 GB — not on memory). Kai's ruling (2026-10-21, §3.10):
"take the recommended option" — a setting, all 19 by default, rather than dropping
the derived planes or storing 16-bit floats, since the display and the readers
address the planes by name.

**The temporal regime.** At 0.2 s frames the same spot changes ~40 % between
frames (D·dt/σ0² 0.55): the isotropic spot then reads D_max/D_min 1.2–1.3 and D_iso
+5 %, and the pooled statistic flags it. The op reports the local time scale over the
pixels where the population moves (|c_s| and |∂ₜc| above 3σ of their noise), for
the faster quarter of the frames (a long quiet tail must not hide a coarse early
phase): ~7 frames there, ~13 at 0.05 s. Under 10 the note says so. It is a
property of the data — faster frames for the feature size — not of the estimator.

**Kinetics beyond free diffusion.** An immobile fraction, binding, uptake and the
acquisition fade all bias an apparent D (measured for the scalar case: imm 0.3 →
0.3, fade 0.05/s → 0.5). The fade is taken out by a reference region (0.90–0.94 →
1.00–1.04 measured), a known loss goes into the equation (a k 1/s cloud reads
2.2–2.7 for 2.0 without it, 1.5–2.0 with it); the rest belongs to FRAP's models.

**Inputs.** ND, a binned scatter table, or SPC through the photon counts per pixel
per frame (`spc_counts_grid`; SPC == ND for the same counts, tested). Every Z plane
and channel is analysed (a 2-D map per plane); the inner axis through `column`.
The time base is the TEMPORAL axis (`time_scale` overrides), the pixel size the
spatial axes.

**The display and the dialog (52b).** Measured on the fixtures above (6–12 seeds;
the survey `claude/stage3-6-increment52b-vector-field-survey.md`): the flux's
direction is noise wherever the moving population is not (median error 85–90°
over 62 % of the isotropic spot's samples); a cut on the magnitude is a weak proxy
and a noise floor estimated from the field itself hides good arrows where the
signal is everywhere, while the tensor's own relative SE (D_iso_se / D_iso < 0.5)
keeps the perturbation's core whole and puts the shown arrows within 6–9° (median)
— hence the default mask. J from the full tensor carries about twice the direction
noise of −D_iso ∇c where the medium is isotropic (Kai: keep J as it is; the
isotropic-where-not-anisotropic variant is an open option). The ellipses are drawn
on request (Kai: "a view button instead of live"; ~6 µs each against ~0.2 µs an
arrow). The live readout runs the op on a crop: with a margin of ⌈4 σ_s⌉ + 2 px 0
of 336 `_difftensor` values differ from the full image's at σ_s 1, 2 and 3 (with
2–6 px up to 264 differ); `t_scale_median` samples every third pixel in flat index
order and so depends on the crop's width. The t_start Detect is FRAP's rule, lifted
into `op_dialogs_shared.h` (`largest_step`) and extended to a rise.

**MATLAB delta.** `op_DiffusionMap.m` computed the pointwise ratio dc/dT ÷ 4·del2(c)
(a scalar D, forward difference, 5 × 5 binning) for 2-D FRAP; that use is FRAP
2.0.0's now and the pointwise ratio is the estimator 2.0.0 already replaced. Nothing
to port.

**Tests.** `tests/core/test_diffusion_estimate.cpp` (the core: filters exact on
quadratics, the temporal kernel, the noise variance, an anisotropic heat kernel
gives its tensor back, the noise correction, the pooled tensor) and
`tests/core/test_diffusionmap.cpp` (through the op: canApply, the tensor spot, the
isotropic spot, the temporal regime, the varying-D field on an explicit
finite-difference solver, the baseline modes, the reference region, the loss, the
flux direction, SPC == ND, the ROI, legacy keys, Z and channels, describe / help;
3.1.0: `outputs` keeps the named planes with the full map's values bit for bit and
the same `_difftensor`, an unknown name fails with the list, and a map over the
per-item limit fails before the analysis while fewer planes run);
`tests/core/test_vector_field.cpp` (the arrows drawn from this op's output on the
isotropic spot point into the bleach, median error < 5°, 12 seeds 0.8–1.6°, the core
shown; 3.1.0: a map that kept Jx Jy D_iso D_iso_se draws the same arrows as the full
map, Jx Jy alone draws them unmasked, and the Tensor view says what is missing). The
dialog is checked offscreen (the live readout == Apply's `_difftensor`,
Detect, Calculate → the pane, the load_params round trip and a 2.0.0 recording).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
