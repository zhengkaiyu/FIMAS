# RICS

*Operation `RICS` 0.1.0 (since increment 93: unfinished, see the design section; the code is 2.1.0's — increment 58: the Femtonics timing keys; 2.0.0 = §3.6 increment 57, 2026-09-29: the minimal fix —
Kai's ruling). The 1.0.0 estimator read D at 0–0.3× or 1.4× on the image sizes
RICS is used on in cells; see the design section. Parked: the two-colour
cross-correlation, maps of D, a w0 calibration mode and a bespoke dialog.*

**What it does.** Raster image correlation spectroscopy measures the
**diffusion coefficient D** and the **number (concentration) of mobile
fluorescent molecules** at steady state, from an ordinary confocal or
two-photon image series — no point-FCS hardware. The raster scan turns space
into time: a pixel to the right was sampled one pixel dwell τp later (µs), a
pixel below one line period τl later (ms). So the spatial autocorrelation of
one frame, G(ξ, ψ), carries µs-to-ms dynamics; averaging over frames only
improves the statistics (Digman et al. 2005, Biophys J 89:1317).

**When to use it.** The mobility of a fluorescent protein (a GFP fusion in the
cytoplasm or nucleus; binding shows as a lower D), and its concentration.
Range about 0.5–500 µm²/s, with τp, τl chosen for it: fast D shows along the
line, slow D across lines.

**When not to.** The diffusing molecule must be the fluorophore and the sample
stationary. Not for a one-off event (a release, a wave — PSDiffusion2D,
FluxMap), not for a non-fluorescent diffusant seen through an indicator
(glutamate through iGluSnFR: the sensor is tethered and reports through its own
kinetics — PSDiffusion2D), not for the spreading of a gradient (DiffusionMap).

## At a glance

**What it is for.** The diffusion coefficient D and the number of mobile fluorescent molecules at steady state, from a raster image series. It takes dense images, photon (SPC) data counted per pixel per frame, and point tables binned to a grid.

**When to use it — and when not.** The cases are in *When to use it* and *When not to* above; the siblings named there are `PSDiffusion2D`, `FluxMap` and `DiffusionMap`. The operation refuses an image smaller than 4 × 4, a region of fewer than 16 pixels, and a plane that is empty or too small to correlate. The reason is shown where the operation was run.

**Choosing the parameters.** The calibration is the measurement (see *Usage* below). `w0_um` (default 0.25) and `wz_um` (default 1.0) are the 1/e² waists of the illumination: calibrate `w0_um` with a dye of known D, because a 10 % error in it is 20 % in D. `tau_p_s` and `tau_l_s` are the pixel dwell and the line period, flyback included. Left at 0 they come from the photons or the file; set them from the instrument when the note says the timing is an estimate. Set `psf` to `two_photon` for two-photon excitation, and `exclude` to `row0` for an analog detector. Keep `detrend` at `moving` unless the result is flagged 3. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** Two items, described in *Output* below: `_rics`, the correlation map with its fit and residual over the lags in µm, and `_ricsfit`, one row per Z plane and channel. The headline numbers are columns of `_ricsfit`: `D_um2s` (µm²/s) with `D_se_um2s`, `N`, `c_nM`, `chi2_red` and `flag`. The note repeats them with the timing, its source and every warning. Three readings go wrong. A `flag` other than 0 means D is not a measurement: 1 is a D outside what the lags resolve, 2 is no fit, 3 is correlated frames under the moving average, where D reads low (use `detrend: stack`, or slower frames). A `timing` of 3 is an estimate that ignores the flyback: D read 10–11 % low with a 36 % line flyback. N is apparent when immobile or background fluorescence is in ⟨I⟩; with dark surroundings, restrict to the cell with an ROI.

## Output

**A missing sample** (NaN — Align's uncovered band, a bad frame) is left out
*(0.1.1, Stage 4 increment 149b4)*: a frame correlates the region's pixels it
measured, each lag divided by that frame's own pair count (its measured mask's
correlation, one more FFT pair for a frame holding a missing sample); its ⟨I⟩ and
its detrend reference (the stack's or the moving window's mean, per pixel over the
frames that measured it) are over the measured samples; a frame measuring under 4
region pixels is skipped, and a lag no frame had a pair at is missing. The note
counts the missing samples. Until 0.1.1 a missing sample was read as **0** before
the FFT — a dark hole in every frame's correlation (a band of 3 columns: D 4.7
for 11.8, measured), ⟨I⟩ and the reference counting it. Data with no missing
sample give the same result to the bit.

- **`_rics`** — ξ × ψ (the lags, µm; (0,0) at the centre) × [Z] × [C] ×
  {`G`, `fit`, `residual`}.
- **`_ricsfit`** — one row per Z plane and channel:

  | column | meaning |
  |---|---|
  | `D_um2s`, `D_se_um2s` | D and its standard error |
  | `G0`, `G_inf` | the amplitude and the constant offset |
  | `N`, `c_nM` | N = 1/G0 molecules in Veff = π^1.5 w0² wz (two-photon: ÷ 2^1.5; FIMAS's FCS convention), and the concentration |
  | `chi2_red` | the fit's reduced χ² |
  | `tau_D_ms` | w0²/4D (two-photon: w0²/8D) |
  | `mean_I`, `bg` | ⟨I⟩ over the region, the background offset used |
  | `frames` | frames correlated |
  | `flag` | 0 ok; 1 D outside what the lags resolve (relative SE > 0.25 or at a bound); 2 no fit; 3 the frames are correlated under the moving average |
  | `tau_p_us`, `tau_l_ms`, `timing` | the timing used and where it came from (0 the parameters, 1 the photons, 2 the metainfo, 3 an estimate) |
  | `frame_corr` | the fitted model's correlation between consecutive frames |

- The **note** gives D ± SE, N, c, the timing and its source, the conventions,
  and every warning.

**N is apparent** when immobile or background fluorescence is in ⟨I⟩ (it is
multiplied by (⟨I⟩/⟨I_mobile⟩)²); D is not affected. Correct an uncorrelated
background with `background: offset`. Digman's papers write G0 = γ/N with
γ = 2^−1.5 and N in (π/2)^1.5 w0² wz — the same physics, a different volume.

## Usage

1. Acquire for RICS: a **unidirectional** scan (bidirectional read D 0.91–0.97
   of the truth), pixels ≈ w0/5 (0.05 µm for w0 0.25–0.3 µm), µs dwell, many
   frames of a steady sample; photon counting where possible.
2. Set the **calibration** — it is the measurement. D ∝ w0²: 10 % in w0 is 20 %
   in D; calibrate w0 with a dye of known D. The timing comes from, in order,
   `tau_p_s` / `tau_l_s`, the photons' macro times (SPC: exact), the file's
   metainfo (B&H HISTInfoExt; Femtonics MESc ResonantClock / Pixelclock, 2.1.0),
   or an estimate from the frame period — flagged, because it ignores the
   flyback (D 10–11 % low with a 36 % line flyback).
3. Restrict to the cell with an ROI when the surroundings are dark (the whole
   frame dilutes ⟨I⟩: N read 0.57×); the correlation over any region shape is
   exact.
4. Keep `detrend: moving` (10 frames) unless the result is flagged 3.

## Batch parameters

```json
{ "detrend": "moving", "window": 10, "fit": true, "fit_radius": 16, "exclude": "origin",
  "pixel_um": 0, "tau_p_s": 0, "tau_l_s": 0, "w0_um": 0.25, "wz_um": 1.0, "psf": "one_photon",
  "background": "none", "bg_offset": 0, "frame_range": [0, -1], "column": -2 }
```

`rois` (the region) is added by the viewer. A 1.0.0 recording replays:
`detrend: "mean"` is `none`, `"immobile"` is `stack`; its other keys are
unchanged. `exclude: row0` is for analog detectors (see below); `psf:
two_photon` for two-photon excitation.

<!-- examples:begin RICS -->
## Worked examples on the template data kit: RICS

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f08_rics.fimas`, item `rics_movie`** (a raster movie of freely diffusing molecules (40 x 40 x 40) for raster image correlation)

```json
{"tau_p_s":1e-5,"tau_l_s":7e-4,"w0_um":0.30,"wz_um":1.5,"pixel_um":0.05}
```

raster image correlation with the scan's clocks: D (um^2/s) and N. It returns: the first value of the plane `D_um2s` = 10 (within 4); the first value of the plane `N` = 4 (within 0.8).

<!-- examples:end RICS -->










<!-- parameters:begin RICS -->
## Parameter reference: RICS 0.1.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `background` | string | `"none"` | `none`, `offset` | offset: an uncorrelated background of bg_offset counts per pixel; N is corrected by (1 - B/<I>)^2 |
| `bg_offset` | number | `0.0` |  | background offset: counts per pixel (dark counts, autofluorescence, a detector offset) |
| `column` | integer | `-2` |  | A non-temporal inner axis: -2 auto (parameter -> plane 0, TCSPC -> sum), -1 sum, >= 0 that plane |
| `detrend` | string | `"moving"` | `moving`, `stack`, `none` | Immobile structure removed: moving = a centred average of `window` frames (follows bleaching and drift), stack = the whole stack's mean image, none = each frame's mean only |
| `exclude` | string | `"origin"` | `origin`, `row0` | origin = (0,0) only (the shot noise; photon counting); row0 = the whole psi = 0 row (an analog detector's pixel-to-pixel correlation) |
| `fit` | boolean | `true` |  | Fit G0 x the free-diffusion model + G_inf for D and N |
| `fit_radius` | integer | `16` |  | The fitted lags: \|xi\|, \|psi\| <= this (px) |
| `frame_range` | array | `[0,-1]` |  | [first, last] frames correlated; -1 = the last |
| `pixel_um` | number | `0.0` |  | Pixel size (um); 0 = the x axis |
| `psf` | string | `"one_photon"` | `one_photon`, `two_photon` | two_photon: the PSF is the illumination squared (w0, wz / sqrt 2) |
| `rois` | array | none |  | The region (serialised ROIs): the correlation over the region's pixels only. Absent: the whole frame |
| `tau_l_s` | number | `0.0` |  | Line period, flyback included (s); 0 = as tau_p_s |
| `tau_p_s` | number | `0.0` |  | Pixel dwell (s); 0 = from the photons, the metainfo, or estimated from the frame period |
| `w0_um` | number | `0.25` |  | Radial 1/e^2 waist of the illumination (um) |
| `window` | integer | `10` |  | moving: frames in the average (the fluctuation it removes is restored by W/(W-1)) |
| `wz_um` | number | `1.0` |  | Axial 1/e^2 waist of the illumination (um) |
<!-- parameters:end RICS -->

<!-- speed:begin RICS -->
## Speed and threads

**Runs on one core** — the correlation of each frame is computed on one core. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end RICS -->

## Design & implementation

*(**0.1.0 since 0.2.180, increment 93** — the version says what the operation
is to the suite: unfinished, to be returned to. Kai, 2026-10-14: "RICS and
G2Corr not fully done yet. We will devote more time to them later"; his rule
for an operation built for future implementation is to keep it, show it, and
give it the lowest version number. The code is the §3.6 pass's — 2.1.0, the
history below — and its results are unchanged; the help's first line says so.)*

*(0.1.1, 149b4: a missing sample left out — the frame's measured mask correlated
for its pair counts, ⟨I⟩, the references and `nacc` per lag; the W/(W − 1)
restoration keeps the window's nominal count where a pixel measured fewer frames
of it, a second-order effect.)*

*(2.0.0, measured first on simulated raster scans: point molecules diffusing in
3-D through a Gaussian PSF, a unidirectional raster, Poisson counts, 8 seeds
per condition; `claude/stage3-6-increment57-rics-survey.md`.)*

**The ACF** (`math/rics.h`, `rics_acf`). Per frame: dI = the frame minus its
detrend reference, minus the region mean; zero-padded to 2nx × 2ny, |FFT|²,
inverse; each lag divided by its number of pixel pairs in the region (the
mask's own correlation) and by ⟨I⟩_f²; frames averaged. The circular FFT of
1.0.0 weighted lag ξ by (1 − |ξ|/nx) — 25 % at the edge of a 16-lag window on
64 px — and could not take a region.

**The offset.** Subtracting a finite frame's mean forces the ACF's sum over all
lags to zero, so it carries a negative offset ≈ −ΣG/N_pix: −0.007 at lag 16
with G0 0.2 on 64², 3.5 % of G0 but 30–100 % of the tail the fit reads D from.
1.0.0 had no offset term:

| D µm²/s | 1.0.0 D · N | 2.0.0 D · N |
|---|---|---|
| 1 | 0.00 · 1.19 | 0.96 · 1.00 |
| 3 | 0.27 · 1.25 | 1.04 · 0.99 |
| 10 | 0.31 · 1.57 | 1.03 · 0.99 |
| 30 | 1.41 · 1.11 | 1.00 · 1.00 |
| 100 | 1.42 · 1.03 | 1.02 · 0.99 |
| 300 | 1.39 · 1.00 | 1.05 · 1.00 |

(64 × 64, 100 frames, detrend none; on 256² the offset is ≥ 16× smaller and
1.0.0 read 0.88–1.06.)

**The fit** (`rics_fit`). G0 and G∞ linear, log10 D by variable projection
(`fit::varpro_fit`) from a 0.1-decade grid, the SE from the LM. τ = |τp ξ +
τl ψ| — SIGNED (1.0.0 used τp|ξ| + τl|ψ|, wrong in the ξ < 0, ψ > 0 quadrant).
The one-photon model with the illumination's 1/e² waists; two-photon is the
same with w0, wz ÷ √2 (two-photon data fitted as one-photon read D 1.31×).

**The detrend.** Immobile structure (5 counts/px on 1.8 mobile, D 10):

| structure | none | stack | moving 10 |
|---|---|---|---|
| static | 0.00 | 1.02 | 1.01 |
| bleaching 30 % | 0.00 | 0.82 | 0.97 |
| drifting 2 px | 0.00 | 0.87 | 1.02 |
| none | 1.03 | 1.02 | 1.00 |

Subtracting a W-frame average removes 1/W of the fluctuation: N read 1.11
without W/(W−1), 1.00 with. The moving average **assumes independent frames**:
with slow D and fast frames (D 1, 74 ms frames: consecutive frames correlated
0.19) it subtracts part of the signal — D read 0.11× (moving 30: 0.61×, stack
0.87×); at a correlation of 0.07 (D 3) it read 1.00×. The op computes the fitted
model's frame-to-frame correlation and flags 3 above 0.1.

**The timing** (`ops/raster_timing.h`, shared with PSDiffusion2D's raster
path). SPC: a pooled within-line slope of the macro times on the pixel (τp),
then the lines' centre times on the line index within frames (τl); odd and even
lines running opposite ways are reported as bidirectional. Recovered to
~1e-5 on a simulated 0.7 M-photon scan. Else the metainfo: B&H HISTInfoExt,
or Femtonics MESc (increment 58) — `ResonantClock` f with
`IsScanUnidirectional` (a bidirectional resonant scan draws a line each half
period: τl = 1/(2f); unidirectional 1/f) and `Pixelclock` (τp = 1/clock); on
Kai's MESc files that is the estimate's τl and τp, now known, and the direction
with them. Else the frame period spread over the lines — flagged.

**Channels** are correlated separately (1.0.0 summed them: two species gave a
meaningless mixture). Two-colour cross-correlation (ccRICS) recovered the
complex's D and amplitude in the survey and is parked.

**Analog detectors** correlate neighbouring pixels along the line. With a
response ≈ τp, `exclude: origin` read D 1.33×, `row0` 1.05× (D 100: 1.31× /
0.99×); with 3 τp neither is right (the filter would have to be in the model).

**Region.** A cell (mobile fluorescence in a disk, 0.1 background): the masked
ACF read D 1.06, N 1.11 (the background, uncorrected; 0.995 with the offset);
the whole frame N 0.57, 1.0.0 N 0.08.

**Tests** (`test_rics`, 17): the ACF against the direct per-lag mean over an
irregular region; the detrend on a static structure under white noise; the fit
on an exact model map (the offset, the signed lag); two-photon; simulated
raster scans (`tests/core/rics_sim.h`, tolerances from 12–24 seeds): D and N
at D 10, a static structure under the moving average, correlated frames
flagged; the background correction; the region's mean; the timing from the
photons (uni- and bidirectional), the metainfo and the estimate; per channel
and Z; SPC == ND; a 1.0.0 recording.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
