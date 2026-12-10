# Peak fit (GaussFit)

**What it does.** Fits a peak to every element's samples along one axis of
the item — each row along x by default — and reports its **position**,
**size** and **amount** as maps. Two jobs: a quick **morphological
estimator** (the diameter of a bead or a small cellular structure from a line
through it, with the right profile for a surface-bound label, which is not a
Gaussian), and **spectra / histograms** (the mean and spread of each of K
components, with their area fractions).

**When to use it.** Sizing beads, vesicles, nuclei or other roundish
structures from a row or a LineProfile through them; measuring a line's or
the PSF's width; decomposing a spectrum or an intensity histogram into
Gaussian components; following a line's width per frame.

## At a glance

**What it is for.** GaussFit fits a peak to every element's samples along one
axis (each row along x by default) and reports its position, size and amount.
The peak is a Gaussian, a bead, shell or slab profile blurred by the PSF, or a
sum of several Gaussians. It works on dense images and 1-D profiles, on photon
(SPC) data as photon counts, and on point tables binned to a grid.

**When to use it — and when not.** Use it to size beads or vesicles from a
row or a `LineProfile` through them, to measure the
width of a line or of the PSF, and to decompose a spectrum or a histogram into
Gaussian components. The operation refuses an item with no axis of the chosen
kind, `n_peaks` above 1 with a shape other than `gaussian`,
`method: logquad` with a shape or several peaks, and an index window of fewer
than 4 samples.

**Choosing the parameters.** Choose `shape` by what is labelled: `sphere` for a
volume-labelled bead, `shell` for a surface-labelled one (a Gaussian mis-sizes
it), `tophat` for a flat structure, `gaussian` for a width or a spread. Measure
`psf_sigma` on sub-resolution beads; leave it at 0 (fitted) only when the
object is clearly larger. For a spectrum or a histogram set
`n_peaks`, and type `centres` when peaks overlap heavily. Drag the shaded band
on the preview (`x_window`) to isolate one peak. Set `weighting` to `poisson`
for photon or camera counts. On a multi-channel item `channel` fits each
channel (the default), their sum or one of them; `bin_radius` pools each
element with its neighbours — the rows round a row along x, the pixels round
a pixel for a spectrum per pixel — by `bin_mode` `sum` (the default: counts
stay counts) or `mean`. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One item, `<name>_gaussfit`, with the
fitted axis replaced by parameter planes: by default `A`, `x0`, `width`,
`fwhm`, `area` and `R2`, plus `diameter` for the shapes and `fraction` for
several peaks (suffixed `_1`, `_2`, …). `x0`, `width` and `diameter` are in
the units of the axis (µm, s, ns); `width` is σ for a Gaussian and R for the
shapes. An element the fit cannot use is NaN, and the note counts them. Three
cautions. A row fit measures the chord where the row crosses
the object: only the centre row gives the diameter. A fitted `psf_sigma` at the
sample spacing means the object is not resolved: give the PSF. Samples at or
above `saturation` (default 65535) are skipped as clipped — judged on the
stored values when a sample is a sum or a pool (a summed decay, summed
channels, a bin), so a sum of unclipped pixels past 65535 is fitted. See
*Tips* below.

**The fitted curve, saved with the result** *(0.2.181, increment 94; Kai: "the fitting analysers need to produce the fitted curve").* The dialog's **Save fit curve** box (in the button row; on by default, and the setting is kept for the session) saves the curve the readout shows as a second item beside the result, `<name>_gaussfit_fit`: the profile (`data`), the fitted `model` and, with several peaks, each component (`peak1`, `peak2`, …), as named columns against the profile's x (the axis the fit ran along). In the viewer it is a curve item — one trace per column, the `model` column drawn over the data — and in the metadata `root|result|GaussFit|fit_curve` = 1 marks it; it is the fit of the **region** the readout fitted (the pixels the dialog pooled), not a per-pixel fit, and a batch run, which has no dialog, gives the maps only. Untick the box for a run whose curve you do not need.

## In detail

**Output.** One item with the fitted axis replaced by a parameter axis
holding the outputs you chose, per peak: `A` (amplitude), `x0` (centre),
`width` (σ for a Gaussian, R for the shapes), `diameter` (2R), `fwhm`,
`area`, `fraction` (share of the total area), and their SEs; global:
`offset`, `psf_sigma`, `chi2_red`, `R2`, `sigma_res`, `n`, `dof`. With
several peaks the per-peak names carry a suffix `_1`, `_2`, …

**The dialog.** The standard analyser arrangement (0.2.173): the parameters
with the **result** beside them, the button row under both, the plot under
that. There is no Calculate: the fit is redone on every change.

- **Fit along** — the axis: **x** (every row, the default), **y**, **z**,
  **T**, the **channel** axis (a spectrum per pixel), a histogram item's
  value axis. **x is** the axis's coordinate (µm, s, ns — so are x0, width
  and diameter) or the sample index; along x, y or z the dialog's **µm | px**
  switch (0.2.188) sets it — µm the coordinate, px the index.
- **Shape** — **Gaussian**: the spread σ and FWHM 2.355σ. The other three are
  the line profile through the object blurred by the microscope's PSF and
  report **R → diameter**: **filled sphere** (a volume-labelled bead, a
  cytoplasmic structure): √(R²−u²); **shell** (a SURFACE-labelled bead, a
  membrane tube crossed): R/√(R²−u²) — bright at the rim with a dip in the
  middle, which a Gaussian mis-sizes; **uniform slab** (a flat structure).
  A row fit measures the chord where the row crosses the object: the centre
  row — or a LineProfile through the centre — gives the diameter.
- **peaks / initial centres** — with the Gaussian shape, K Gaussians summed
  for a spectrum or a histogram of mixed populations. The centres are found
  automatically (the K strongest separated maxima); type them when peaks
  overlap heavily or a weak one sits on a strong one's flank.
- **Background** — **fitted** (the default: a background of 2.5 % of the peak
  tripled the width of a fit without it), **none**, or the **profile
  minimum** subtracted first. **PSF σ** — for the shapes, in axis units;
  measure it on sub-resolution beads, or leave it at *fitted* when the
  object is clearly larger than the PSF. **saturation** — samples at or
  above it are skipped as clipped: set it to the detector's maximum.
- **Method** — **nonlinear least squares** (every shape, K peaks, a fitted
  background, uncertainties) or the **log-quadratic** closed form (one
  Gaussian, no fitted background, 60× faster, biased by any background).
  With `method: logquad` and `offset` left at its default `fit`, the offset
  is switched to `none` without a message; ask for `offset: min` to have the
  profile minimum subtracted first.
  **weights** — *Poisson* (1/√counts) for photon or camera counts makes the
  uncertainties honest.
- **Segment** — the standard range row, in x: **A** (the default) fits the
  whole axis and the boxes show it; press **P** and **drag across the plot**
  from one end of the segment to the other — the one peak you want out of
  several — and both ends are set (on samples) and A goes up; or type the
  ends, or drag an edge of the shaded band. Esc or P again before the drag:
  nothing changes. (A recording's index window `fit_range` is shown as the x
  range of its samples: the same samples.)
- **Channel** — shown for an item with two or more channels when the fit is
  not along them: **each** (one fit per channel; the box beside chooses the
  channel the preview shows, starting on the one the viewer shows), the **sum
  of the channels**, or **one channel**.
- **Neighbourhood bin** — the radius and the pool: each element's samples are
  pooled over the centred (2r+1) window in x and y, never along the axis
  fitted (along x the rows y ± r — a cleaner profile through a bead; rows off
  its centre cross it on shorter chords, so keep r small against the radius;
  along the channels the pixels round a pixel — a spectrum per pixel at low
  counts). **sum** (the default): the samples stay counts, so Poisson weights
  stay honest; A and the area are per window. **mean**: per pixel. The radius
  **is** the viewer's cursor bin — set here or in the viewer, the other
  follows (a recording's bin is given to the viewer when it is restored).
- **Inspect region / Restrict Apply** — the preview shows the **cursor pixel**
  (along x **the row through the cursor — click a bead's centre**; along y the
  column; along the channels the pixel's spectrum — pooled exactly as Apply
  pools it, so the readout **is** Apply's value there), the whole image, or a
  drawn region (its mean profile; along x or y over the region's rows /
  columns holding each sample, the samples outside it left out and counted).
  Restricted, Apply fits (along x or y) only the samples inside the region on
  each line — **draw a box round one bead** and only its rows are fitted, on
  its columns; along other axes only the elements inside the region. The box
  is live only with an ROI selected. A sample with a clipped stored value
  behind it is left out of the preview's fit, as Apply leaves it out, and the
  readout says how many.
- **Outputs** — tick what you need; per-peak outputs are written for every
  peak. The list opens with `A`, `x0`, `width`, `fwhm`, `area` and `R2` ticked
  whatever the shape: tick `diameter` for a bead and `fraction` for several
  peaks (a batch step with no `outputs` gets them).
- **Result** — beside the parameters: a table with a column per peak and a
  row for **x0 ± SE**, **σ or diameter ± SE**, **FWHM**, **A**, the area and
  the area share; under it the region and what Apply does, what the preview
  reads (the channel, the frame or z shown, the bin and its pool, the samples
  outside the region, those with a clipped value behind them), then the
  offset, the PSF, χ²/dof, R² and n.
- **Preview** — the profile with the **fitted curve**, each peak's component
  when there are several, the fitted segment shaded. It is the op's own
  function on the op's own x: **what you read is what Apply writes**.
- **The result in the main viewer** — the result's parameter axis is labelled
  by name (A, x0, width …) on a trace along it and on an image axis.

**Tips.** For a bead, pick the shape by what is labelled — volume or surface
— and give the PSF σ you measured; the readout's FWHM tells you how much a
Gaussian would have overstated the size. When a fitted PSF comes out at the
sample spacing, the object is not resolved from the PSF: give the PSF. Use
Poisson weights on counts; the SEs then mean what they say (±1 SE covered
67 % in the tests, 58 % without). For a histogram, apply the fit along the
value axis and read the fractions as the mixture weights.

<!-- examples:begin GaussFit -->
## Worked examples on the template data kit: GaussFit

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f19_curves.fimas`, item `gauss_peak`** (one-dimensional curves with known parameters: a line, a Gaussian peak, an exponential decay, a damped oscillation)

```json
{}
```

a Gaussian peak: centre 9 um, sigma 1.5 um. It returns: the first value of the plane `x0` = 9 (within 0.05); the first value of the plane `width` = 1.5 (within 0.05); the first value of the plane `A` = 100 (within 3).

<!-- examples:end GaussFit -->










<!-- parameters:begin GaussFit -->
## Parameter reference: GaussFit 2.1.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `axis` | string | `"x"` | `x`, `y`, `z`, `temporal`, `channel`, `tcspc`, `parameter`, `generic` | The axis fitted along; x is its coordinate |
| `baseline` | string | `"none"` | `none`, `min` | Legacy name of offset (none \| min); ignored when offset is given |
| `bin_mode` | string | `"sum"` | `sum`, `mean` | The bin's pool: the window's sum (counts: the Poisson weights stay honest) or its mean (per pixel) |
| `bin_radius` | integer | `0` |  | Neighbourhood bin: each element's samples are pooled over the centred (2r+1) window in x and y, never along the fitted axis (the viewer's binned cursor); 0 = off |
| `centres` | array of number | `[]` |  | Initial peak centres in x (empty = found automatically) |
| `channel` | any | `"keep"` |  | keep \| sum \| <index>: the channels when they are not the fitted axis (keep = one fit per channel) |
| `column` | integer | `-2` |  | Inner axis not being fitted: index to pick, -1 = sum, -2 = auto (PARAMETER: 0; TCSPC/GENERIC: sum) |
| `fit_range` | array of integer | `[0,-1]` |  | Index window [lo,hi] along the axis (-1 = end) |
| `fit_range_x` | array of integer | `[0,-1]` |  | Legacy name of fit_range |
| `method` | string | `"nlls"` | `nlls`, `logquad` | Nonlinear least squares, or the closed-form log-quadratic (single Gaussian, offset none / min) |
| `n_peaks` | integer | `1` |  | Gaussians summed (spectra, histograms); shapes fit one peak |
| `offset` | string | `"fit"` | `fit`, `none`, `min` | Background: fitted, none, or the profile minimum subtracted |
| `outputs` | array of string | `[]` |  | Result parameters in order (empty = the shape's defaults): per peak A x0 width diameter fwhm area fraction A_se x0_se width_se diameter_se (suffix _k for peak k), global offset offset_se psf_sigma psf_sigma_se chi2_red R2 sigma_res n dof |
| `psf_sigma` | number | `0` |  | Shapes: the PSF sigma in axis units (0 = fitted) |
| `rois` | array | none |  | Optional ROI restriction: along x / y the samples inside the region on each line; otherwise the elements inside it |
| `saturation` | number | `65535` |  | A sample whose stored value reaches this is skipped as saturated (a summed or pooled sample: any stored value behind it) |
| `shape` | string | `"gaussian"` | `gaussian`, `sphere`, `shell`, `tophat` | The profile: Gaussian, or a filled sphere / surface-labelled shell / uniform slab through a Gaussian PSF |
| `weighting` | string | `"unit"` | `unit`, `poisson` | poisson = 1/sqrt(counts) weights for photon / camera counts |
| `x_source` | string | `"axis"` | `axis`, `index` | x = the axis's physical coordinate, or the sample index |
| `x_window` | array of number | `[]` |  | Raw-x window [lo,hi]; empty = open |
<!-- parameters:end GaussFit -->

<!-- speed:begin GaussFit -->
## Speed and threads

**Uses every compute thread** — every element's peak fit is its own, and the elements are shared among the threads — one curve is one thread's work.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end GaussFit -->

**A missing sample** is left out of the binned pools *(2.1.1)*: the sum of the window's measured samples, and its largest measured value for the clipping test.

## Design & implementation

*(hardened 2026-06-05; fine pass — baseline 2026-06-08; §3.6 increment 46 —
the 1-D peak fit, 2026-09-25; Stage 3 increment 91b — 2.1.0: the cursor
pixel, the neighbourhood bin (sum / mean) and the channel rule, saturation on
the stored values, 2026-10-13; 2.1.1 (149b2): the binned pools leave a missing sample out)*

**Purpose (Kai, 2026-09-25).** "The gaussian fit (1D fit) was originally
designed as a quick way to fit spherical beads, small cellular structure
projections to estimate the sizes. It would be good to retain these functions
as a morphological estimator. It should be noted that a surface bound
fluorophore doesn't exhibit true gaussian fit. You may wish to modify it a bit
to let the tool still be valid. The second purpose is to fit spectral data or
multipeak distributions where we need to estimate the mean and spread of each
distribution within the histogram."

**Measured before the change (the survey, `/root/h/gf_survey.cpp`).** Poisson
data, σ = 3 px, 400 draws: the log-quadratic estimator (the old default) was
fine with no background (σ bias +0.05 px at a peak of 200, +0.5 at 10) but
read **9.9 px on a 2.5 % background** (bg 5 / peak 200) and 13.5 on bg 20;
`baseline: min` barely helped (9.7). The offset-free NLLS (the old "robust"
option, and what the dialog always used) was biased too under background
(peak 50 / bg 20: +17 px). The NLLS **with a fitted offset** was unbiased in
every case down to peak 10 / bg 5 (−0.13 ± 0.7 px) at the no-background RMSE.
The dialog fitted NLLS on the region MEAN while the op fitted the
log-quadratic per row: one noisy row read σ 14.2 (Apply) vs 3.7 (preview).
x0 and σ were pixels whatever the pixel size; three separate output items;
NaN poisoned the log-quadratic row (NaN passes both the `≤ 0` and the
`≥ saturation` test); SPC input passed `canApply` and was refused. Cost:
log-quadratic 0.4 µs / row, NLLS 25 µs (a 512×512×100 stack in 1.2 s
single-thread). Saturation exclusion and truncation were right.

**The core function.** `core/include/fimas/math/fit/peak_fit.h`:
`fit::fit_peaks(spec, x, y, n)` → `PeakFitResult`. `PeakFitSpec`: `shape`
(`PeakShape`: Gaussian, Sphere, Shell, TopHat), `n_peaks`, `offset`
(`OffsetMode`: Fit, None, Min), `psf_sigma` (> 0 fixed, 0 fitted), `method`
(NLLS / LogQuad), `weighting` (Unit / Poisson), the raw-x window,
`saturation`, `init_centres`, `want_se`. The shapes are unit-peak profiles
`peak_shape_profile(shape, d, R, σ_psf)`: Gaussian exp(−d²/2R²); sphere
R∫cos²φ·G(d − R sinφ)dφ; shell R∫G(d − R sinφ)dφ (the substitution u = R sinφ
removes the rim singularity; midpoint rule with ≥ 8 nodes per σ_psf,
64…2048 nodes; a PSF below R/50 is treated as R/50); top-hat by erf. Verified
against brute-force references to 1e-8 (sphere, top-hat) and 1e-13 (shell,
φ-reference). The models are VARPRO models on the shared backend
(`ShapePsfModel` with p = (x0, R[, σ_psf]) and the linear amplitude
[+ offset]; the existing `MultiGaussianModel` for K peaks). Initial guesses:
the K strongest separated maxima of a 3-point-smoothed profile (or the given
centres) with a half-max width; for the shapes the centroid and the second
moment (R = √3·sd top-hat, 2·sd sphere, √2·sd shell); a DIP (a dark object on
a bright background) is guessed on the flipped profile and fits with A < 0.
**Two-stage weighted fit**: the unit-weight solution seeds the weighted one —
a cold-started Poisson-weighted LM found a degenerate flat solution (R →
span, R² ≈ 0) in 2.5 % of draws; seeded, never. **SEs from the full model's
Jacobian**: the backend's SEs are conditional (amplitudes given the nonlinear
parameters and vice versa) and covered 46–57 %; `detail::full_model_se`
computes Cov = χ²_red·(JᵀWJ)⁻¹ over every parameter by central differences.
With Poisson weights on Poisson data ±1 SE covers 64–67 %; with unit weights
on Poisson data 46–58 % — heteroscedastic noise, not a bug: the manual and
the tooltip say to use the weights. Per component: A, x0, width, diameter,
FWHM (numeric for the blurred shapes), area, fraction, the SEs; global
offset, PSF, χ²_red, R², residual σ, n, dof, the skip counts; `predict(x)`
and `component(k, x)` for plots. Timing per 64-sample profile: Gaussian
0.04 ms, sphere / shell with the PSF given ≈ 14 ms, fitted ≈ 17–20 ms.

**Identifiability (measured).** A shell of R = 4 px: the fitted Gaussian
FWHM reads 8.9 (σ_psf 0.5), 9.3 (2), 11.9 (4) for a diameter of 8, with R²
0.74 → 0.9997 — at σ_psf ≥ R the shell IS a Gaussian to the data. The shell
model with the PSF given returns 8.000 at every σ_psf; with the PSF fitted it
returns 8.000 and the PSF exactly on noise-free data. Under Poisson noise
(sphere d = 6 px, PSF 1, peak 100 / bg 10) the diameter is unbiased (+0.001,
RMSE 0.35 px).

**The op (2.0.0).** `axis` (x | y | z | temporal | channel | tcspc |
parameter | generic), `x_source` (axis | index), `shape`, `n_peaks`,
`centres`, `offset` (+ the legacy `baseline` none | min), `psf_sigma`,
`method` (nlls | logquad; `fit`, the pre-2.0 name, is accepted as nlls;
logquad with `offset: fit` runs with offset none), `weighting`,
`fit_range` (+ the legacy `fit_range_x`), `x_window`, `saturation`, `column`,
`outputs` (empty = the shape's defaults), `rois`. The shared
`ops/axis_profiles.h` plumbing (with LinFit 2.0): `axis_coordinates` and
`AxisSampler` (the inner-axis rule, the output dims). ROI restriction along
x / y: the samples inside the mask on each line (fewer than four → NaN, a
line the region does not touch → NaN silently); along other axes: the
elements inside it. SPC through `spc_counts_grid`, which keeps ONE of the
frame axis and the decay: along x, y or z a photon movie is fitted on its
counts with the frames summed (the note says so), where an image of the same
data is fitted frame by frame — Split the photon item along `T` first for a
fit per frame. One item `<name>_gaussfit`
with the PARAMETER axis (was three items). The note records everything.
`canApply`: ND any axis > 3 samples; SPC x / T / decay > 3; point data
nx > 3.

**The dialog.** `GaussFitDialog`: axis / x-source / shape / peaks / centres /
offset / PSF / saturation / method / weights / segment / inner-column
controls, a checkable outputs list (per-peak names expanded to `_k`), the
shared region list with "Restrict Apply", a `DecayPanel` with editable window
edges (→ the x window), the fitted curve as the overlay, each peak's
component (offset + component) as dashed curves when K > 1, and the
**Result** box (a table and its notes; once two status lines). The region profile uses the op's `AxisSampler`; with a region
along x / y the samples outside the region's extent are NaN on the profile —
exactly what Apply fits on those lines. `build_params` / `load_params`
round-trip every control (a stale axis, an unknown value → false, the amber
banner; the legacy `baseline` and `fit_range_x` are read). Offscreen harness
`gui46` (18 checks): live == Apply for a Gaussian line with a NaN and a
pedestal (A, x0 6.4 µm, σ 1.0 µm, offset, R², n, SE), a surface-labelled bead
(shell, diameter 0.600 µm; the Gaussian FWHM 0.68), a two-peak spectrum along
the channel axis (means, σ, fractions), a dragged x window (`x_window`
recorded), a box round one bead with Restrict (33 samples on its rows, other
rows NaN), SPC photons along x with Poisson weights, and a sphere recording
restored byte for byte.

**2.1.0 (increment 91b, 2026-10-13).** Kai, after Linear Fit's 91: *"please
implement it to gauss fit"*, *"give the option of sum or mean"*. Linear Fit's
pieces, shared rather than copied: `channel` through the shared
`ops::AxisSampler`'s `ChannelRule` (`parse_channel_param`), `bin_radius` +
`bin_mode` through `ops::BinPool` / `parse_bin_params` / `pool_radii` on
`NeighbourhoodView` (`Pool::Sum` / `Pool::Mean`), the dialog's cursor row,
channel row and bin row from `tools/fimas_viewer/src/profile_inspect.{h,cpp}`
(Linear Fit's dialog moved onto the same file). **The pool sums by
default** here — the samples stay counts, so the Poisson weights and the SEs
stay honest, and x0, the width and the diameter do not depend on it; Linear
Fit means by default (a slope keeps its units). **Saturation on the stored
values.** `fit_peaks` skips a sample ≥ `saturation`; on a summed sample that
test is wrong both ways — a sum of unclipped pixels passes the detector's
maximum (three rows peaking at 40 010 sum to 120 030: the 2.0 test skipped the
whole top of the peak), and a mean hides a clipped pixel. The same was latent
since 2.0 for a summed decay (`column` sum: four bins of 20 000 sum to 80 000
and were skipped). Whenever a sample is a sum or a pool (a pool, a summed
inner axis, summed channels) the op now tests the largest STORED value behind
it — `AxisSampler::sample_max` on a `NeighbourhoodView(…, Pool::Max)` — skips
the sample when it reaches `saturation`, counts it in the note, and gives
`fit_peaks` no saturation of its own; an unsummed sample is tested as before
(the result bit for bit as 2.0). The dialog flags the same samples
(`profile_inspect::profile`'s `clipped`) and leaves them out of the preview's
fit, so the cursor's readout stays Apply's value. A line the region does not
touch is now counted as outside the region in the note.

**Edge cases.** Fewer than parameters + 1 usable samples → NaN element. A
transform-free op: values are fitted as they are. `n_peaks` > 1 with a shape
other than Gaussian, an unknown output, `n_peaks` > 16 → refused with a
message. A fitted PSF on an object smaller than the PSF is not identifiable —
give it. The log-quadratic gives no SEs.

**Future (noted).** A 2-D bead model (the shapes' 2-D projections) for
sizing off the image directly rather than off a line; a Lorentzian / Voigt
peak for spectra; per-element σ maps as weights.

**Tests.** `tests/core/test_peak_fit.cpp` (new, 7): the shape integrals vs
brute force; each shape's parameters and the diameter; a Gaussian on a
pedestal under Poisson noise with the SE coverage under Poisson weights; the
three-peak mixture and an overlapping noisy pair; the shell-vs-Gaussian
point; the sphere under Poisson noise with weights (no degenerate fits);
skips, the log-quadratic, a dip, the parsers. `tests/core/test_gaussfit.cpp`
(11): canApply; a clean Gaussian in µm, the fit window in full coordinates,
the index option, the legacy window name; the pedestal — fitted offset vs
log-quadratic and the legacy `baseline: min`; the shell and sphere diameters
in µm vs the Gaussian FWHM; a two-component spectrum along the channel
axis; NaN and saturation skipped; ROI along x; SPC along x and a histogram
item along a generic axis; help headings; the note and refused requests;
cancel. Increment 91b (+6): the channel rule (keep / sum / an index, the
refusals); the bin along x — the rows pooled, the sum by default (A 1200 for
rows 2–4, the background summed too, the cut window at the edge), the mean,
σ and x0 unchanged (never along the profile), an unknown pool refused;
saturation on the stored values of a pool (three bright rows past 65 535
fitted with every sample, a clipped pixel skipping exactly the rows whose
window holds it, an unsummed sample tested as before); a summed decay judged
on its bins; summed channels judged on each channel; the version. The dialog: `gui114` (38 checks: the cursor along x
= Apply's row bit for bit, unpooled, summed and averaged; the bin linked to
the viewer both ways and restored; a spectrum per pixel at the cursor, pooled;
the channel row; saturation in the preview = Apply; the region along x; no
new key for a step that uses none of it).

**`channel` written as text** *(0.9.115)*: `"0"` is channel 0 (`parse_channel_param` reads an index as text too), so a step holding it so ran with that channel and no note says otherwise (`reads_number_text`; until 0.9.115 the note said it ran at "keep").

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
