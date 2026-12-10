# Linear fit (LinFit)

**What it does.** Fits a straight line `y = slope · x + intercept` to each
element's samples along one axis of the item — every pixel's values over time
by default — and returns the **gradient**, the **intercept** and their
statistics as images (or as one row for a 1-D trace). With the axis scales it
is also the log-log fit that gives a **power-law exponent**, the semi-log fit
that gives a **rate and a time constant**, a Lineweaver–Burk or Guinier plot.
A window selects the **segment that is linear**.

**When to use it.** A bleaching rate or a linear drift per pixel; the slope of
D(t) vs t or of an MSD (through the origin if you wish); the exponent of a
log-log plot; a quick lifetime from ln(counts) vs t; a titration slope
(frames = concentrations); an illumination gradient along x; any analysis
where a segment behaves linearly and you need its gradient and intercept.

## At a glance

**What it is for.** LinFit fits a straight line `y = slope · x + intercept` to
every element's samples along one axis (each pixel over time by default) and
returns the gradient, the intercept and their statistics. It works on dense
images and 1-D traces, on photon (SPC) data as photon counts, and on point
tables with two or more frames, binned to a grid.

**When to use it — and when not.** Use it wherever a segment of the data is
linear: a bleaching rate or drift per pixel, the slope of D(t) or of an MSD, a
power-law exponent from a log-log plot, a rate and time constant from a
semi-log plot. For a lifetime from a decay at low counts use `ExpFit`. The
operation refuses an item with no axis of the chosen kind, an unknown axis,
scale, method or output name, and an index window of fewer than 2 samples.

**Choosing the parameters.** `axis` is the axis the line runs along; the
default `temporal` gives a rate per second per pixel. `y_scale` set to `ln`
gives a semi-log fit (`rate`, `tau`); a logarithm on both `x_scale` and
`y_scale` gives a power law (`exponent`). `x_window` picks the segment that is
linear: drag the shaded band on the preview, then read the residual σ and R².
Set `method` to `theil_sen` when the trace carries transients that cannot be
windowed out. `outputs` defaults to `slope` and `intercept` only; add
`slope_se`, `R2`, `n`, `tau` or `exponent` as needed. On a multi-channel item
`channel` fits each channel (the default), their sum, or one of them;
`bin_radius` pools each pixel with its neighbours for noisy data — by
`bin_mode` `mean` (the default, as the viewer's binned cursor shows it: a slope
keeps its units) or `sum`. `rois` restricts the fit to a region — along x
or y to the samples inside it on each line. The rest are in the *Parameter
reference* below.

**What you get, and how to read it.** One item, `<name>_linfit`, with the
fitted axis replaced by one plane per requested output. The slope is per unit
of x: T in s, the decay in ns, spatial axes in µm. `intercept` is the value at
x = 0 of the axis (t = 0 of the recording), whatever window was fitted. An
element with fewer than two usable samples is NaN. The note records the axis,
the x unit, the scales, the method, the windows and how many elements were
fitted. Two things are commonly misread. Under a log scale, samples at or below
zero are skipped, so read `n` beside the slope. A segment that is not linear
still returns a slope; a low `R2` shows it. See *Tips* below.

**The fitted curve, saved with the result** *(0.2.181, increment 94; Kai: "the fitting analysers need to produce the fitted curve").* The dialog's **Save fit curve** box (in the button row; on by default, and the setting is kept for the session) saves the curve the readout shows as a second item beside the result, `<name>_linfit_fit`: the profile (`data`), the fitted line (`model`) and `model_sem`, half its 1 σ band, as named columns against the profile's x. In the viewer it is a curve item — one trace per column, the `model` column drawn over the data with the band as ± `model_sem` — and in the metadata `root|result|LinFit|fit_curve` = 1 marks it; it is the fit of the **region** the readout fitted (the pixels the dialog pooled), not a per-pixel fit, and a batch run, which has no dialog, gives the maps only. Untick the box for a run whose curve you do not need.

## In detail

**Output.** One item with the fitted axis replaced by a parameter axis holding
the outputs you chose: `slope`, `intercept`, their standard errors, `R2`,
`R2_adj`, `sigma` (residual SD), `n` (samples used), `dof`, `p` (two-sided
test of slope = 0), and — when the axis scales define them — `y0` (the
amplitude / prefactor), `rate` and `tau`, `exponent`, each with its SE.

**The dialog.** The standard analyser arrangement (0.2.173): the parameters
with the **result** beside them, the button row under both, the plot under
that. There is no Calculate: the fit is redone on every change.

- **Fit along** — the axis: **T** (time, seconds; the default — a rate per
  second per pixel), **z / x / y** (µm), the **decay** (ns), a **parameter**
  axis. A 1-D item (a trace, a profile, D(t) vs t) is fitted the same way.
- **x is** — the axis's **coordinate** (the default), the **index** (0, 1, 2
  …) — along x, y or z the dialog's **µm | px** switch (0.2.188) sets these
  two — or **typed values**: one x per sample, comma-separated — a titration
  series `0, 50, 100, 200, 400` for five frames at those concentrations.
- **Axis scales** — transform x and y before the fit: `linear`, `ln`,
  `log10`, `1/x`, `x²`, `√x`. **ln / log10 on y** with a linear x is a
  semi-log fit: the readout gives the **rate** (d ln y / dx), **τ** = −1/rate
  and the **amplitude**. **Both axes logarithmic** is a log-log fit: the
  readout gives the **exponent** and the **prefactor**. `1/x` with `1/y` is a
  Lineweaver–Burk plot (1/intercept = Vmax); `x²` with `ln y` fits a
  Gaussian's ln I vs x². Samples a transform cannot take (y ≤ 0 under a log)
  are skipped, never poisoned; the `n` output gives the samples that were
  used (the result's note counts elements, not skipped samples).
- **Method** — **Least squares** (OLS), or **Theil–Sen**: the median of all
  pairwise slopes, which a few outlying samples do not move (an outlier at the
  end of a 50-sample window moved the OLS slope 28 %, Theil–Sen 1 %; a
  3-frame stimulus transient on a bleach: 9 % vs 0 %).
- **Segment** — the standard range row, in x: **A** (the default) fits the
  whole axis and the boxes show it; press **P** and **drag across the plot**
  over the part of the curve that is linear — both ends are set (on samples)
  and A goes up; or type the ends, or drag an edge of the shaded band. Esc or
  P again before the drag: nothing changes. (A recording's index window
  `fit_range` is shown as the x range of its samples when that takes the same
  samples; with typed x values out of order it is kept as recorded.)
- **Constraints** — **Fix intercept at** a value (0 for a line through the
  origin — an MSD; log A for a known prefactor under log-log), or **Fix slope
  at** a value and fit only the intercept. Fixed values are in the fitted
  (transformed) coordinates.
- **Inner column** — shown when the item has an inner axis (parameters or a
  decay) that is not the one being fitted, e.g. D(t) vs t stored as T ×
  (D, se): pick the column to fit (D = 0) or **sum** it (a decay → the
  intensity).
- **Channel** — shown for an item with two or more channels when the fit is
  not along them: **each** (one fit per channel, the result keeps the channel
  axis — the box beside chooses the channel the preview shows), the **sum of
  the channels**, or **one channel** (only that one is fitted). It starts on
  the channel the viewer is showing.
- **Neighbourhood bin** — the radius and the pool: each element's samples are
  pooled over the centred (2r+1) window in x and y, never along the axis
  fitted (along x the rows y ± r, along y the columns): the pool of the
  viewer's binned cursor. **mean** (the default: a slope keeps its units, an
  edge pixel is not read low) or **sum** (counts pooled; the slope per
  window). The radius **is** the viewer's cursor bin — set it here or in the
  viewer and the other follows (a recording's bin is given to the viewer when
  it is restored). Apply pools the same way; the result keeps full
  resolution.
- **Inspect region / Restrict Apply** — the preview shows the **cursor
  pixel** (along x the row through the cursor, along y the column — pooled by
  the bin exactly as Apply pools it, so its readout **is** Apply's value
  there), the **whole image** or an enclosed ROI (draw one with the buttons;
  the mean profile — along x or y over the region's rows / columns that hold
  each sample, the samples outside it left out and counted). Apply fits every
  element, or only the region when restricted: along x or y the samples
  inside it on each row / column (a line it does not touch → NaN), along
  another axis the pixels inside it (outside → NaN). The box is live only
  with an ROI selected.
- **Outputs** — tick the result parameters you want, in the listed order.
- **Result** — beside the parameters: **slope ± SE**, **intercept ± SE**,
  **R²**, **p**, and the physical parameters (exponent and prefactor, or rate,
  τ and amplitude); under it the region and what Apply does, what the
  preview reads (the channel, the frame or z shown, the bin, the samples
  outside the region), then n, the residual σ, and how many samples were
  skipped and why.
- **Preview** — the region's profile along the axis with the **fitted line**
  and its **±1σ band** (the uncertainty of the mean line), the fitted segment
  shaded; log axes follow the fit's scales. It is the op's own function on the
  op's own x: **what you read is what Apply writes**.

**Tips.** The intercept is the value at x = 0 of the axis (t = 0 of the
recording), whatever window you fit — for a bleach that is F₀. Set the
segment on the plot, then read the residual σ and R²: a segment that is not
linear shows a structured residual and a low R². For photon data (SPC) the
fit runs on photon counts per element along T or along the decay (along x, y
or z the frames are summed first, and the note says so; an image of the same
data is fitted frame by frame); low counts
make ln(counts) noisy — pool a region first or use the decay fitters for a
lifetime. Theil–Sen is the safe choice when a trace carries transients you
cannot window out.

<!-- examples:begin LinFit -->
## Worked examples on the template data kit: LinFit

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f19_curves.fimas`, item `line`** (one-dimensional curves with known parameters: a line, a Gaussian peak, an exponential decay, a damped oscillation)

```json
{"axis":"x","output_se":true}
```

a straight line along X: slope 2 per s, intercept 3. It returns: the first value of the plane `slope` = 2 (within 0.02); the first value of the plane `intercept` = 3 (within 0.15).

**`f20_images.fimas`, item `bleaching_movie`** (image scenes with a known answer: frames shifted by known amounts, a bleaching movie, a radial pattern, two lifetime populations, a cell under stripes)

```json
{"y_scale":"ln"}
```

a semi-log line along T per pixel: the bleaching rate, -1/tau = -0.25 per s. It returns: the median of the plane `slope` = -0.25 (within 0.01).

**`f20_images.fimas`, item `bleaching_movie`** (image scenes with a known answer: frames shifted by known amounts, a bleaching movie, a radial pattern, two lifetime populations, a cell under stripes)

A chain, each step on the first output of the one before:

1. `Detrend` `{"bleach":"exp"}`
2. `LinFit` `{"y_scale":"ln"}`

the bleaching divided out: the movie is flat again but for the pulse. It returns: the number of items it gives = 1.

<!-- examples:end LinFit -->










<!-- parameters:begin LinFit -->
## Parameter reference: LinFit 2.1.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `axis` | string | `"temporal"` | `temporal`, `z`, `x`, `y`, `channel`, `tcspc`, `parameter`, `generic` | The axis fitted along; x is its coordinate |
| `bin_mode` | string | `"mean"` | `mean`, `sum` | The bin's pool: the window's mean (a slope keeps its units) or its sum |
| `bin_radius` | integer | `0` |  | Neighbourhood bin: each element's samples are pooled over the centred (2r+1) window in x and y, never along the fitted axis (the viewer's binned cursor); 0 = off |
| `channel` | any | `"keep"` |  | keep \| sum \| <index>: the channels when they are not the fitted axis (keep = one fit per channel) |
| `column` | integer | `-2` |  | Inner axis not being fitted: index to pick, -1 = sum, -2 = auto (PARAMETER: 0; TCSPC/GENERIC: sum) |
| `fit_range` | array of integer | `[0,-1]` |  | Index window [lo,hi] along the axis (-1 = end) |
| `fix_intercept` | boolean | `false` |  | Hold the intercept at `intercept` (fitted coordinates) |
| `fix_slope` | boolean | `false` |  | Hold the slope at `slope` |
| `intercept` | number | `0` |  | The fixed intercept |
| `method` | string | `"ols"` | `ols`, `theil_sen` | Least squares, or the robust Theil-Sen median slope |
| `output_r2` | boolean | `false` |  | Legacy: append R2 |
| `output_se` | boolean | `false` |  | Legacy: append slope_se |
| `outputs` | array of string | `["slope","intercept"]` |  | Result parameters, in order: slope intercept slope_se intercept_se R2 R2_adj sigma n dof p y0 y0_se rate rate_se tau tau_se exponent exponent_se |
| `rois` | array | none |  | Optional ROI restriction: along x / y the samples inside the region on each line; otherwise the elements inside it |
| `slope` | number | `0` |  | The fixed slope |
| `x_scale` | string | `"linear"` | `linear`, `ln`, `log10`, `reciprocal`, `square`, `sqrt` | Transform of x before the fit |
| `x_source` | string | `"axis"` | `axis`, `index`, `values` | x = the axis's physical coordinate (T in s), the index, or x_values |
| `x_step` | number | `0` |  | Legacy: > 0 sets x = index * x_step |
| `x_values` | array of number | `[]` |  | Explicit x per sample along the axis (x_source = values) |
| `x_window` | array of number | `[]` |  | Raw-x window [lo,hi] (the linear segment); empty = open |
| `y_scale` | string | `"linear"` | `linear`, `ln`, `log10`, `reciprocal`, `square`, `sqrt` | Transform of y before the fit |
<!-- parameters:end LinFit -->

<!-- speed:begin LinFit -->
## Speed and threads

**Uses every compute thread** — every element's line is its own, and the elements are shared among the threads.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a line along T through every pixel of a 512 × 512 × 200 movie: 3.00 s on one thread, 0.58 s on 14 (5.2×). On a workstation with 16 cores (32 hardware threads): 1.96 s on one thread, 0.26 s on 32 (7.6×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end LinFit -->

**A missing sample** is left out of the binned pool *(2.1.1)*: the mean (or sum) of the window's measured samples, missing when it measured none.

## Design & implementation

*(hardened 2026-06-05; fine pass — ROI restrict 2026-06-08; §3.6 increment
45 — the general line fit, 2026-09-25; Stage 3 increment 91 — the region
along x / y, the channel rule, the bin and the cursor, 2026-10-13; 91b —
`bin_mode` mean / sum, the dialog's pieces shared with Gauss Fit in
`profile_inspect`, 2026-10-13; 2.1.1 (149b2): the binned pool leaves a missing sample out)*

**Purpose.** The straight-line fit as a core tool, used along any axis of an
item per element of the others.

**The core function.** `core/include/fimas/math/fit/line_fit.h`:
`fit::fit_line(spec, x, y, sigma, n)` → `LineFitResult`. `LineFitSpec`
carries the axis scales (`AxisScale`: linear, ln, log10, reciprocal, square,
sqrt), the method (`LineMethod`: OLS — weighted when σ is given — or
Theil–Sen), the raw-x window, fixed intercept / slope (in the fitted
coordinates) and `absolute_sigma`. The function transforms, windows, skips
non-finite and out-of-domain samples (counting each), calls the shared
estimators in `math/fit/linear.h` (`linear_regression`, `theil_sen_line` — no
second estimator lives here; `LinReg` gained the fit sums, the intercept SE
and cov(a, b)), and reports slope, intercept, both SEs, the covariance, R²,
adjusted R², the residual SD, χ² / reduced χ² when σ is given, dof, the
two-sided Student-t `p_slope` (via `beta_inc` from `model_select.h`), the
transformed-x extent, and the **back-transformed parameters** by the delta
method: `y0` = the raw y where the transformed x is 0 (x = 0 for a linear x,
x = 1 for a log x — the prefactor, x → ∞ for a reciprocal x — the asymptote),
`rate` / `tau` for a log y on a linear x, `exponent` for log-log with the
bases reconciled. `predict(x)` and `band(x, k, lo, hi)` give the fitted raw y
and the ±k·SE band of the mean line (var(a)u² + var(b) + 2u·cov). σ is the
raw-y uncertainty, propagated through the y transform; by default the SEs are
scaled by √(χ²/dof) (relative weights, scipy's `absolute_sigma = false`).
Theil–Sen's SE is the MAD-based robust one and its t-test approximate.

**The op (2.0.0).** `axis` (temporal | z | x | y | channel | tcspc | parameter
| generic), `x_source` (axis | index | values) + `x_values`, `x_step`
(legacy: x = index · step), `x_scale`, `y_scale`, `method`, `fit_range`
(index window), `x_window`, `fix_intercept` / `intercept`, `fix_slope` /
`slope`, `column` (a non-fitted inner axis: pick, −1 = sum, −2 = auto:
PARAMETER → 0, otherwise sum), `outputs` (named, ordered; the legacy
`output_r2` / `output_se` append), `rois`. x for `axis` is the descriptor's
`physical_at(i)` — T converted ms → s so the slope is per second (as before),
non-uniform axes by their stored values. The fitted axis (and a picked /
summed inner axis) is replaced by the PARAMETER axis; every element fits
independently (`parallel_rows`, progress + cancel); an element with fewer
than two usable samples is NaN and counted. **SPC input** goes through
`core/include/fimas/spc/spc_counts_grid.h`: `spc_counts_grid(spc, keep T,
keep TCSPC)` counts the photons per (x, y, z, [T], c, [t]) with the frame
counter decoded by `spc_split_frame` (a Z stack lands in its planes — the
defect `to_ndim_array()` carried until 0.2.151), one axis kept so the grid stays an
intensity movie or a decay stack, never the T × t product. The note records
the axis, the x source and unit, the scales, the method, both windows, fixed
parameters, the inner column, how many elements were fitted and how many
were not, the outputs, and the photons counted for SPC. `canApply` is true
for an image with any axis of ≥ 2 samples, photon data with two or more
frames or decay bins, and a point table with two or more frames (the dialog
picks the axis; a still image fits along x).

**2.1.0 (increment 91, Kai's quick test of 2026-10-12, items 4 and 5).**
*"Linfit the roi part doesn't do anything, it seems always fit to the whole
image"* — found in 90: along x or y the region was ignored by the op
(`roi_restrict_mask` skipped for a spatial fit) and by the dialog's preview
alike, and a still image has only x and y to fit along. Now GaussFit's rule:
along x / y the samples inside the region on each row / column (`roi_excluded`
per sample), a line it does not touch NaN and counted as outside; along the
other axes the elements, as before (checked: a region along T picks its
pixels). *"Linfit doesn't specify channels, also binning doesn't exist in
cursor mode or whole images … we should have matching cursor mode with bin set
either in the main viewer or in the dialogue"* — `channel` (keep | sum | an
index) is a rule of the shared `ops::AxisSampler` (`ChannelRule`,
`parse_channel_rule`; a summed or picked channel axis leaves the output dims
like a collapsed inner axis; a fit along the channels ignores it), so any
analyser on the sampler can take it. `bin_radius` wraps the source in
`NeighbourhoodView` with its new `mean` option — the window mean, cut at the
edge — with the half-width along the fitted axis 0 (along x: rx 0, ry r).
The mean, not the sum the photon analysers pool with (ExpFit, YT fit, dF/R):
a slope is not scale-invariant — the sum multiplies it by the window's size
and reads an edge pixel, whose window is cut, low. It is what the viewer's
binned cursor shows (`get_trace_in_neighbourhood(…, mean = true)`, the trace
axis pinned when it is a displayed axis). The dialog gained the **cursor
pixel** in its region list (the op's own element through the op's own view —
bit for bit the samples Apply fits there), the shared **Neighbourhood bin**
row linked both ways to the viewer's cursor bin (`cursor_bin_setter` /
`cursor_moved`, as ExpFit and Phasor), and the **Channel** row; a region or
the whole image with a bin is computed as weights over the plane (the mean
over elements of window means = Σ w_q v_q), one pass, not a window per
element. Both new parameters are written only when not the default, so a step
that uses neither is the step it was. A recording along x / y that carried a
region now fits inside it (it was ignored). **91b:** `bin_mode` (mean, the
default, | sum — `NeighbourhoodView`'s `Pool`), and the dialog's cursor /
channel / bin pieces moved to `tools/fimas_viewer/src/profile_inspect.{h,cpp}`,
shared with Gauss Fit 2.1.0 (which pools by the sum by default).

**Measured before the change (the survey, `/root/h/lf_survey.cpp`).** (1)
The op fitted x = i·dx from the WINDOW START while the dialog fitted the
absolute time: on y = 2 + 3t with `fit_range` [10, 49] the intercept map read
5 (the value at the first fitted frame), the dialog's status line 2 (the value
at t = 0) — the slopes agreed. One convention now: x is the axis's own
coordinate, so the intercept is F₀. (2) Two NaN frames in 50 gave the op a
NaN slope and R² 0 for that pixel while the dialog skipped them (slope 3, R²
1) — the op now skips non-finite samples through the same function. (3) SPC
input: `canApply` said yes and `execute` refused silently (the ND-only
over-claim shared by seven analysers) — fixed by the counts grid. (4)
`slope_se` and R² were right: Monte Carlo (20 000 draws, n = 50, σ = 0.5):
±1 SE covered 67.6 % (t(48): 67.9), ±2 SE 94.8 %, mean SE 0.0488 vs the SD of
the slopes 0.0491 and the theory 0.0490. (5) Robustness: an outlier at
frame 47 of 50 moved the OLS slope from 3.05 to 3.91 (SE 0.05 → 0.56),
Theil–Sen 3.07; a 3-frame +30 transient at the end of a −20/s bleach: OLS
−18.3 (9 % off), Theil–Sen −20.0. (6) The MATLAB `op_LinFit.m` is a 22-line
fragment of the PSDiffusion D-vs-t `robustfit`; that job lives in
PSDiffusion (Theil–Sen), and LinFit is the standalone tool.

**Kai's ruling (2026-09-25).** "General linear fit will be used in many
places. It would be useful to have it in the core library … DT vs T or
log-log plots or any other data analysis that has certain segments that has
linear behaviour and we need to extract the gradient and intercept. Try to
make the tool generalised for most scientific need of linear fit." Hence the
core function, the axis scales, the segment, the constraints, the statistics
and the physical parameters above.

**The dialog.** `LinFitDialog` (analyser frame): axis / x-source / scales /
method / segment / constraints / inner-column / channel / neighbourhood-bin
controls, a checkable outputs list, the shared region list (cursor pixel,
whole image, ROIs) with draw buttons and "Restrict Apply to region", a `DecayPanel` preview with `set_window_editable(true)` — dragging
the band's edges emits `window_edge_moved(lo, hi)`, which becomes the x
window — the fitted line as the overlay trace, the ±1σ band as two component
curves (excluded from the auto-Y range), log axes following the scales, and
the result beside the parameters (a `ReadoutPanel`). The region profile along the axis is the mean over the
region's elements of the value the op fits (the other axes at the displayed
z / frame, the channel by the channel row; a non-fitted inner axis picked or
summed by the op's rule; along x / y per sample over the region's lines that
hold it), the cursor's the op's element itself; SPC items go through the same `spc_counts_grid`, cached per item ×
axis. `build_params` / `load_params` round-trip every control (a legacy
`x_step` ≠ 1 or an axis the item lacks → false, the amber banner). Offscreen
harness `gui45` (16 checks): the live readout equals Apply for a NaN-bearing
trace (slope, intercept, R², n, SE, p), log-log (exponent, prefactor, t = 0
skipped), a dragged x window on a bent trace (slope 2, n 51, `x_window`
recorded), Theil–Sen with an outlier, SPC counts along T (40 photons/s), a
fixed prefactor under ln/ln restored by `load_params` byte for byte, and a
4×4 image whose pixels share one trace (the region-mean readout equals every
pixel's result).

**Edge cases.** Fewer than two usable samples → NaN element (counted). A
degenerate design (all x equal) → not ok. n ≤ 2 → SEs NaN (no residual dof);
an exact line → p = 0. A transform's domain excludes a sample → skipped (the
dialog's result says how many; the result's note does not — it records
the elements fitted and not fitted only, so read the `n` plane). `x_values` of the wrong
length, an unknown axis / scale / method / output, a `column` outside the
inner axis, a `channel` that is not keep / sum / a channel of the item →
refused with a message. Along x or y a line the region does not touch is NaN
(counted as outside the region, not as unfitted).

**Future (noted).** York (errors in both variables) and IRLS-bisquare are
one function each on the same spec if a use appears; σ per element (a
weighted per-pixel fit from a companion SE map) is a `sigma_item` parameter
away — the core already takes σ.

**Tests.** `tests/core/test_line_fit.cpp` (new, 12): the power law on every
log-base pairing; the exponential decay (rate, τ, amplitude); fixed intercept
and slope; the x window; skips counted; the Monte-Carlo calibration of the
SEs, the p-value and the band; σ relative vs absolute with χ²; σ propagated
through ln y; Theil–Sen; Lineweaver–Burk; the Gaussian; the parsers and the
edges. `tests/core/test_linfit.cpp` (19): the five earlier tests (`x_step`
kept as the legacy index step; `canApply` now true for any axis ≥ 2) and
fourteen for 2.0.0 — the axis coordinate as the regressor (intercept at
t = 0 whatever the window), NaN samples skipped and `n`, log-log, semi-log,
Theil–Sen, the fixed intercept, the x window, `x_values`, a fit along z in
µm, SPC along T and along the decay (τ = dt/ln 2 from the geo fixture) and a
Z stack decoded into its planes, the inner PARAMETER column, the help
headings, the note, cancel. Increment 91 (+7): the region along x and along
y (the region's gradient alone, its samples counted, a row it misses NaN),
along T (its pixels), the channel rule (keep / sum / an index, the refusals,
a fit along the channels), the bin along T (the window mean: interior
x² + 2/3, the cut corner 0.5, the intercept in its units; bin 0 = per pixel to
the bit) and along x (rows pooled, never the profile: exact against
`fit_line` on the pooled rows), the version; 91b (+2): the bin through a
summed decay, and `bin_mode` sum (the window sum; `max` refused). The dialog:
`gui113` (the
cursor pixel = Apply's value at that pixel, the bin linked both ways, the
channel row, the region along x in the preview and in Apply).

**`channel` written as text** *(0.9.115)*: `"0"` is channel 0 (`parse_channel_param` reads an index as text too), so a step holding it so ran with that channel and no note says otherwise (`reads_number_text`; until 0.9.115 the note said it ran at "keep").

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
