# Flux / flow map (FluxMap)

*Operation `FluxMap` 3.0.0 (§3.6 increment 56, 2026-09-28: two modes — the
arrival map of a WAVE and the per-frame optical flow of a moving STRUCTURE — one
item with `vx` / `vy` planes for the [vector-field layer](FIMAS_Manual_VectorLayer.md),
a per-wave / per-frame summary, the dialog on the analyser frame). The 2.0.0
estimator read a wave at 4–24 % of its speed; see the design section. 3.0.1
(Stage 4 increment 149b4, 2026-11-07): a missing sample is left out. 0.9.110 (160f, the review of 160e; the operation unchanged): a result re-opened is restored from its step with the form filled from the bare step first - a setting the step leaves out is the operation's default, not the form's last value - and a result of the bare step `{}` re-opens restored where the form then builds it (it asked "Overwrite a stored result?" at every update: the dialog shows an automatic value resolved, which the check took for another setting). 3.0.2 (Stage 4 increment 166, A.4, 2026-12-09): the units each axis on its own — µm/frame for an item with a pixel size and no frame time, where px/frame was written though the speed was computed with the pixel size. 3.0.3 (Stage 4 increment 168, the review of 166): the output axes keep the item's own steps — none where it has no frame time or pixel size (1000 ms a frame and a 1 µm pixel were written); the note's wave times are in frames there, and it says the tables' `_s` / `_um` columns hold frames / px. 3.0.4 (Stage 4 increment 172, the review of 168): a pixel size only where **both** axes have one — one axis alone mixed µm and px (a 30° front read 49° at 15.2 px/s for 20.2) or drew the arrows askew; such an item reads px on both axes (the wave list's `x0_um` / `y0_um` from 0 in px) and the note says so. With no frame time the times count frames from the item's first; the flow trace's note names its `_s` column only (it has no `_um` column). 3.0.5 (Stage 4 increment 176, the review of 172, L1): a `time_scale` over an axis with no frame time does not make its origin a time, and over an axis that has one the origin goes on the `time_scale`'s clock.*

**What it does.** Measures how a **pattern moves** (advection): which way and how
fast a wave front crosses the field, a structure travels, the tissue drifts. The
result is a velocity per pixel (`vx`, `vy`, `v_mag`, `theta_deg`), drawn as
arrows, plus the numbers to quote: per wave (front) or per frame (flow).

**When to use it — and which mode.**

| what moves | mode | examples |
|---|---|---|
| an EVENT that passes each pixel once per wave (a rise, then a decay) | **front** (default) | Ca²⁺ waves (intra- and intercellular), spreading depolarisation (voltage dyes / GEVIs, intrinsic optical signal, NAD(P)H / FAD), cortical waves, activation maps (optical mapping) |
| a pattern carried along, frame to frame | **flow** | organelle / vesicle traffic, cell migration, cytoplasmic streaming, drift |

**Not diffusion.** A population *spreading* is [DiffusionMap](FIMAS_Manual_DiffusionMap.md)'s:
its contours move inward at the core while the molecules move out, and FluxMap
reads it at 80–135° from the flux. DiffusionMap reads a moving pattern as a false
D. They are complementary.

## At a glance

**What it is for.** FluxMap measures how a pattern moves: which way and how fast
a wave front crosses the field, a structure travels or the tissue drifts. It
gives a velocity per pixel and a summary per wave or per frame. It reads dense
movies, photon (SPC) data and scatter data.

**When to use it — and when not.** `mode: front` is for an event that passes
each pixel once per wave; `mode: flow` is for a pattern carried along from
frame to frame (the table above). A population spreading by diffusion is
`DiffusionMap`'s. The operation refuses an image smaller than 4 × 4 or a movie
of fewer than 3 frames, and in flow mode a frame range in which no frame has a
full time window for the given `wt`.

**Choosing the parameters.** `mode` is the first decision: a wave read in flow
mode is 6–34° off. In front mode, `min_prominence` and `min_height` are an
upstroke's rise and peak in noise sd; when no wave is found the note says to
lower them or blur more (`sigma_s`). `w` is the fit box and the map's
resolution: 5 px is steadier, 3 px finer and noisier. In flow mode, `wt` is 2
for slow motion and 1 when the pattern moves more than about `sigma_s` px over
the time window; the dialog and the note say when. `sigma_s` at 0 takes the
mode's default; larger steadies the noise and coarsens the map. The rest are in
the *Parameter reference* below.

**What you get, and how to read it.** Two items. Front mode gives
`<name>_front` (planes `T_s`, `vx`, `vy`, `v_mag`, `theta_deg`, `rel_se`,
`kappa`, `flag`, one step of the wave axis per wave) and `<name>_waves`, one
row per wave. Flow mode gives `<name>_flow` (`vx`, `vy`, `v_mag`, `theta_deg`,
`grad_snr`, `normal`) and `<name>_flowtrace`, one row per frame. Speeds are in
µm/s; per frame on an item with no frame time, in px on one with no pixel size — each axis on its own, and the result's note says which scale the item lacks (until 3.0.2 it wrote px/frame whenever either was missing: a pixel-calibrated item's speed was µm/frame all the same). Quote `_waves` or `_flowtrace`, not
a pixel. Three readings go wrong. Where `flag` is 1 (a source or a collision)
the speed does not hold. Where `normal` is 1, only the motion across the
pattern was measurable. In flow mode a note warning that the motion over the
time window exceeds sigma means the speed reads low. **Output** below gives
every plane and column.

## In detail

**A missing sample** (NaN — Align's uncovered band, a bad frame, a Detrend hole) is
left out *(3.0.1)*. Front: each blurred value is the Gaussian mean of the samples its
window measured; a pixel's missing frames are bridged between its measured ones
before the onset search, as the event detectors do (a straight line with the trace's
own noise — a bare line deflated the finder's noise estimate under a long gap);
an onset whose half-rise falls on a bridged sample is not reported (the rise happened
somewhere in the gap — on MUnit_1 a 22-frame gap read a half-rise at its middle), and
a pixel that measured nothing has no onset. Flow: a missing sample is replaced,
for the derivative filters, by the local quadratic fit of the measured samples
around it (as in DiffusionMap; within about 0.85 σ of a measured sample — an output
whose window reaches one farther in is that fit over its measured taps), the time
derivative is the slope over the measured frames (at least wt + 1 of them), the
warp's taps read their measured corners, and a window sample is (gradient, time
derivative) together: a pixel missing in a frame, or whose time derivative is
missing, is no sample of any window in that frame, and a pixel missing in a frame
has no flow value there; the background gate reads each
pixel's mean over the frames it measured. The note counts the missing samples.
Until 3.0.1 a missing sample was read as **0**: in front mode the band's end was an
upstroke (a fake onset 3 frames after the band at every band pixel, measured) and a
frame left missing dropped EVERY pixel's onsets; in flow mode a hole of 0 bent the
derivatives and ran through the window sums. Data with no missing sample give the
same result to the bit.

**Output.**

- **front** — `_front`: X × Y × [Z] × wave × [C] × PARAMETER, one step of the
  wave axis per wave in order of arrival (the frame slider walks the waves):

  | plane | meaning |
  |---|---|
  | `T_s` | the onset (the half-rise of the upstroke), s (frames with no frame time) |
  | `vx`, `vy`, `v_mag` | the front's velocity, normal to itself, µm/s (per frame with no frame time, px with no pixel size) |
  | `theta_deg` | atan2(vy, vx) on the image axes (x right, y down) |
  | `rel_se` | the plane fit's relative standard error |
  | `kappa` | how much ∇T changes across the half-box, relative to itself |
  | `flag` | 1 where κ > kappa_max: a SOURCE (T a cone) or a COLLISION (a ridge) — the plane and its speed do not hold there |

  `_waves`: one row per wave — `t_first_s`, `t_last_s`, `x0_um`, `y0_um` (the
  mean position of the earliest onsets: where the wave started), `n_px`,
  `area_um2`, `speed_median`, `speed_p25`, `speed_p75` and `theta_deg`, `R`
  (the circular mean direction and its resultant length) over the shown pixels,
  `shown_frac`, `flagged_frac`.
- **flow** — `_flow`: X × Y × [Z] × T × [C] × {`vx` `vy` `v_mag` `theta_deg`
  `grad_snr` `normal`} — `grad_snr` is the box's gradient energy over its noise
  expectation (the arrows' mask), `normal` 1 where only the motion across the
  pattern is measurable (the normal flow); `_flowtrace`: per frame `t_s`,
  `speed_median`, `speed_p25`, `speed_p75`, `theta_deg`, `R`, `shown_frac` over
  the region.

**Parameters.**

- **mode** (front) — see above. **sigma_s** (0 = the mode's default: front 2.5 px,
  flow 2 px) — front: the blur before the onsets are timed; flow: the derivative
  scale. **frame_range** ([0, −1]).
- *front:* **w** (5 px) — the plane-fit half-box, the map's resolution (5 read
  0.3–2°, 3 is finer and noisier). **min_prominence** (5 sd) — an upstroke's rise.
  **min_height** (5 sd) — its peak above the trace's median; it rejects the
  tallest noise peak of a quiet trace. **min_area** (50 px) — the fewest linked
  onsets that make a wave. **kappa_max** (0.5) — the flag. **rel_se_max** (0.1) —
  what the summary and the arrows count as shown.
- *flow:* **wt** (2) — frames each side for the time derivative; **1 when the
  pattern moves more than ≈ σ over the time window** (the dialog and the note say
  so). **window** (4 px) — the box. **warp** (1) — iterations along the current
  estimate. **aperture** (0.05) — the normal flow where the box's smaller
  gradient eigenvalue is below this fraction of the larger. **snr_min** (3) —
  shown. **bg_threshold** (0 = off).
- **rois**, **column**, **time_scale** as the other analysers.

**Tips.** A wave in flow mode is 6–34° off (most of a wave's frames are its decay,
where the gradient is weak): use front. A static structure under a moving signal
(a small ΔF/F on a structured background) breaks flow's brightness constancy — it
reads ~0; front reads each pixel's onset against its own trace and is unaffected
(1.6–2° on a 5 % ΔF/F). Quote `_waves` (or `_flowtrace`), not a pixel. A curved
front (a wave spreading from a point) reads 1–3 % fast over the fit box at 10–30
px from its source; the source itself is flagged.

**The dialog.** Left: **what moves** (the mode and σ), the mode's parameters
(front: the fit box, the rise and peak thresholds, the smallest wave, the flag,
the shown threshold; flow: the time window — the user's choice, the readout says
when 1 is advisable —, the box, the warp, the aperture, the shown threshold, the
background), **where and when** (the region, the frames, the inner axis, the frame
time). Right, LIVE, through the op itself on a crop around the region (the margin
covers the blur or the filters and the box, so the numbers are Apply's): front —
the arrival time against the distance along each wave's direction (a straight
line whose slope is 1 / speed) and each wave's start, speed, direction and shown /
flagged fractions; flow — the region's median speed per frame with its quartiles,
the direction, the normal-flow share and the displacement over the time window.
**Calculate** shows the result below — the arrival map (front) or the speed
(flow) — with the arrows on (flagged or uncertain pixels hidden by the layer's
mask); **Apply** puts both items in the tree, and the main viewer draws their
arrows too.

<!-- examples:begin FluxMap -->
## Worked examples on the template data kit: FluxMap

No worked example on the kit yet.

<!-- examples:end FluxMap -->










<!-- parameters:begin FluxMap -->
## Parameter reference: FluxMap 3.0.5

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `aperture` | number | `0.05` |  | flow: the normal flow where the box's smaller gradient eigenvalue is below this fraction of the larger |
| `bg_threshold` | number | `0` |  | flow: pixels whose mean over the analysed frames is below this are outside (0 = off) |
| `column` | integer | `-2` |  | A non-temporal inner axis: -2 auto (parameter -> plane 0, TCSPC -> sum), -1 sum, >= 0 that plane |
| `frame_range` | array | `[0,-1]` |  | [first, last] frames analysed; -1 = the last |
| `kappa_max` | number | `0.5` |  | front: flag a pixel where the gradient of T changes by more than this fraction of itself across the half-box (a source or a collision) |
| `min_area` | integer | `50` |  | front: the fewest linked onsets (px) that make a wave |
| `min_height` | number | `5` |  | front: an upstroke's peak above the trace median, in noise sd (rejects a quiet trace's tallest noise peak) |
| `min_prominence` | number | `5` |  | front: an upstroke's rise, in noise sd of the pixel's blurred trace |
| `mode` | string | `"front"` | `front`, `flow` | front = a wave's arrival map (Ca2+ waves, spreading depolarisation, activation); flow = per-frame optical flow (moving structures, streaming, drift) |
| `rel_se_max` | number | `0.1` |  | front: what the per-wave summary (and the arrows) count as shown: the plane's relative SE below this |
| `rois` | array | none |  | Regions to analyse (serialised ROIs); the maps are NaN outside and the summaries are theirs. Absent: the whole image |
| `sigma_s` | number | `0` |  | The spatial scale (px): front = the blur before the onsets, flow = the derivative scale. 0 = the mode's default (front 2.5, flow 2) |
| `snr_min` | number | `3` |  | flow: what the per-frame summary (and the arrows) count as shown: the box's gradient energy over its noise expectation |
| `time_scale` | number | `0.0` |  | ms per frame; 0 = the item's TEMPORAL axis |
| `w` | integer | `5` |  | front: the plane-fit half-box (px); the map's resolution |
| `warp` | integer | `1` |  | flow: iterations that re-take the time derivative along the current estimate (0 = the direct solve) |
| `window` | integer | `4` |  | flow: the optical-flow half-box (px) |
| `wt` | integer | `2` |  | flow: frames each side for the time derivative; 1 for a large displacement per frame |
<!-- parameters:end FluxMap -->

<!-- speed:begin FluxMap -->
## Speed and threads

**Uses every compute thread** — the frames' optical flow (and the fronts' local planes) are shared among the threads.

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: a 512 × 512 × 100 movie: 4.51 s on one thread, 1.44 s on 14 (3.1×). On a workstation with 16 cores (32 hardware threads): 3.84 s on one thread, 1.08 s on 32 (3.5×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end FluxMap -->

## Design & implementation

**The engine (core `ops/fluxmap.h`, shared by the op and the dialog's live readout).**

*Front.* (1) Each frame blurred at σ_s (`math/detect/scale_space.h` `blur_frame`).
(2) Each pixel's upstrokes found by the PeakDetect finder (`math/detect/peaks.h`
`find_peaks_1d`, diff-MAD noise, prominence and height ≥ 5 σ, separation 5
frames, width ≥ 2) with the trace's END not a base (`PeakSpec::open_end`, new in
56), and each onset read as the half-rise from the LEFT base (`half_rise_times`,
new in 56). (3) The onsets grouped into waves: links between 4-neighbours'
onsets that are mutual nearest in time, taken in order of increasing lag; a merge
is refused when it would put two onsets of one wave on one pixel (a wave passes a
pixel once); groups under `min_area` dropped; waves numbered by their first
onset. (4) Per onset, a plane T = a + gₓu + g_yv over the (2w+1)² box of the same
wave: v = g / |g|², `rel_se` = √tr Cov(g) / |g| from the residual; and a quadratic
beside it: κ = ‖H‖·r / |∇T(0)| (r = w·max(dx, dy)) — how much the gradient changes
across the half-box relative to itself; κ > `kappa_max` flags the pixel (Kai's
ruling 7). Rows in parallel.

*Flow.* DiffusionMap's scale-space derivatives (`math/diffusion_estimate.h`
`DerivativeFilters`: σ_s; ∂ₜ as a quadratic over ±wt frames), the Lucas–Kanade
box sums through summed-area tables, the noise variance plane from the second
time difference (`noise_variance`). Where λ₂ < aperture · λ₁ the normal flow along
the dominant gradient; elsewhere the 2-D solve. `warp` iterations re-take ∂ₜ along
the current estimate (frame f+k sampled at x + u·k·dt, bilinear) and solve for the
correction with the same structure tensor. grad_snr = (a₁₁ + a₂₂) / (Σ var ·
(C_xx + C_yy)) with the filters' covariance factors. Frames in parallel.

**Measured** (the survey `claude/stage3-6-increment56-fluxmap-survey.md`;
harnesses m56 / m56b / m56t; 96² or 64² px at 1 µm, 0.05 s frames, Poisson noise,
4–12 seeds):

| | 2.0.0 (window 5) | 3.0.0 |
|---|---|---|
| planar wave, 1 px / frame | 31–34° · speed 0.15 | front 0.3–0.4° · 1.00 |
| planar wave, 3 px / frame (2.0.0), 5 px / frame (3.0.0) | 68–72° · 0.04 | front 0.9–1.4° · 1.00–1.01 |
| radial wave | 21° · 0.18 | front 0.2–0.4° · 1.01–1.02, the source flagged (100 %) |
| two waves 4.5 s apart | — | front: 2 waves, 0.3–0.4° · 1.00 |
| low SNR (F0 20, ΔF/F 0.5) | — | front 1.3–1.6° · 1.00–1.02 |
| 5 % ΔF/F on a structured baseline | 87–90° · 0.02 | front 1.6–2.4° · 1.00–1.01 |
| texture, 0.3 / 1 px / frame | 13° · 0.66 / 6° · 0.59 | flow 6.2–6.8° · 1.01–1.02 / 2.1–2.3° · 0.99 |
| texture, 3 px / frame | 15° · 0.36 | flow (wt 1) 2.7–2.8° · 0.95 |

**Traps found on the way.**
- *The aperture problem hides behind noise.* On a planar front every box's
  gradients are parallel: the 2-D solve is ill-posed — noiseless it read 89° and
  46× the speed; with noise it looked plausible (19°). The normal-flow fallback is
  exact noiseless and 5.5° noisy.
- *PeakDetect's x_lo is not an onset:* it is the half-PROMINENCE crossing from the
  HIGHER base; near a movie's end the right base is high and the onset moves late
  with distance — speed 0.96. The left base gives 1.00 (`half_rise_times`).
- *The finder's end is a base* (findpeaks' "extend to the end"): a front whose
  tail outlasts the movie had a small prominence — 6–9 % of onsets lost, a
  quarter at low SNR; `open_end` recovers them (0–2 % lost).
- *A quiet trace's tallest noise peak has a prominence of about its range* (≈ 6 σ
  over 300 frames); the blur correlates them in space, and 79–90 false "waves" of
  10–260 px appeared on a long movie. The height gate (5 σ above the median)
  removes them.
- *One bad link merges two waves* in union-find (2 of 4 seeds): hence the lag
  order and the one-onset-per-pixel-per-wave rule.
- *Upstrokes as peaks of the slope* (the cardiac dF/dt max) fail on slow
  upstrokes (0–2 % found at 0.1 px / frame after the blur): the level-based
  half-rise does not.
- *DiffusionMap's errors-in-variables correction* did nothing on textures and
  cut coverage to 21–61 % with speeds 1.15–7.8× on waves: not used.
- *The LK residual SE is not a mask:* the arrows fit well and are wrong together.
  grad_snr ≥ 3 takes a low-SNR wave from 34° to 13° (21 % shown).
- *Warping* removes the displacement bias (3 px / frame: 0.33 → 0.95 with wt 1)
  and costs little at slow motion (5.4 → 6.1° at 0.3 px / frame); a second
  iteration gains nothing.
- *The singular-place flag:* κ > 0.5 flagged 99–100 % of the samples at a source
  or a collision and 0–2 % of good ones; κ > 0.3 flagged 3–24 % of good ones,
  κ > 1 only 57 % of a collision.

**Inputs.** ND, a binned scatter table, or SPC through the photon counts per pixel
per frame (`GridSource` in the plugin helpers — lifted from DiffusionMap, which
uses it too); every Z plane and channel on its own (waves are per plane); the
calibration from the X / Y / T axes (`time_scale` overrides T).

**2.0.0 recordings** (`window_size`, `bg_threshold`, `min_eig`, no `mode`) replay
in flow mode with `window_size` as the box; `min_eig` is noted as no longer
applying. 2.0.0 wrote two items `_Vx`, `_Vy`; 3.0.0 writes one item with named
planes (Kai: nothing downstream was keyed on the old names).

**MATLAB delta.** `op_FluxMap.m` output `gradient(∂c/∂t / c)` on 5 × 5 bins — a
crude proxy; nothing to port.

**Tests.** `tests/core/test_fluxmap.cpp`: flow exact on a quadratic translation
(the 2-D solve forced), a static field zero; the normal flow exact on a clean
front where the 2-D solve is ill-posed; front over seed populations (planar at
0.2 / 1 / 5 px per frame, two waves, low SNR, a structured baseline — direction,
speed, shown, the `_waves` row); the source and the collision flagged; flow on
textures (0.3 / 1 px per frame at wt 2, 3 px per frame at wt 1; wt 2 without a
warp reads low); grad_snr as the mask; SPC == ND; Z and channels; the ROI
(inclusive RECT) and the frame range; a 2.0.0 recording; describe / help (a ###
per schema key). Tolerances from 12 seeds per case (gcc); each test runs 4.
`test_peak_detect.cpp`: `open_end` and `half_rise_times`. `test_vector_field.cpp`:
the layer's mask on FluxMap's planes and the op's radial front (arrows out, the
source hidden).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
