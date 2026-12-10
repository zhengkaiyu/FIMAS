# Indicator transients at known AP times (YTfit)

**What it does.** You have a fluorescence trace, line scan or movie of a
**single-wavelength indicator** — a calcium dye in a bouton, the original use
(Yulia's `op_YTfit.m`), or a K⁺ / Na⁺ / Cl⁻ sensor, iGluSnFR, iGABASnFR, in
any structure — and you know *when* the action potentials (or stimuli) were
given. For every element and every AP it reads the peak and the baseline
windows, turns the peak into a **concentration** with the indicator's own
binding curve, fits the **rise and decay**, and writes a summary over the
train. The concentration needs the resting fluorescence and the resting
concentration: the first is **measured** on the trace, the second is a number
or, when you have one, a **map** (a FLIM-derived [Ca²⁺] map).

**When to use it.** Quantifying transients at *known* times — a train of APs
in a line scan, a stimulus in a movie — as concentrations and kinetics rather
than ΔF/F alone. For responses at *unknown* times use the event finders; for a
map of *whether* pixels respond use PixelStimLogic.

**Before it.** Nothing is required: with Frest measured the reading is
scale-invariant, so raw **background-corrected** F and F/F₀ give the same
concentration. Subtract the background first (dF_R's `background`, or Arithmetic) —
an offset does change the ratio. Bleaching and movement are Detrend's job.

**Output.** Two items:

| item | axes | planes |
|---|---|---|
| `<item>_ytfit` | the element grid | `Fpeak`, `Fbase`, `dF_Fbase`, `dF_Fmax`, `<X>peak`, `d<X>_free` — the six 1.1.0 planes, now the **mean over the APs** of the per-AP values — then `tau_rise`, `tau_decay` (over the APs where determined), `Frest`, `Fmax`, `noise`, `n_ap`, `<X>0` |
| `<item>_ytfit_ap` | the element grid **+ a T axis of one sample per AP** (origin the first AP, step the mean interval) | `Fpeak`, `Fbase`, `dF_Fbase`, `dF_Fmax`, `<X>peak`, `d<X>_free`, `<X>base`, `facilitation`, `tau_rise`, `tau_decay`, `t_peak`, `z`, `dF_Fbase_se`, `<X>peak_se` |

`<X>` is the *Species* label: `Ca` gives `Capeak`, `dCa_free`, `Cabase`, `Ca0`
(the 1.1.0 names); `K` gives `Kpeak`… The per-AP item is the one to plot along
T for a train (the peaks growing, the baseline accumulating); the summary is
the map.

## At a glance

**What it is for.** YTfit quantifies the transients of a single-wavelength
indicator at known action-potential or stimulus times. Per element and per AP
it reads a peak and a baseline window, turns the peak into a concentration with
the indicator's binding curve, fits the rise and decay, and summarises over the
train. It reads dense traces, line scans and movies, a scatter table binned to
its grid, and photon (SPC) data as counts per frame.

**When to use it — and when not.** Use it when the times are known and a
concentration or kinetics is wanted rather than ΔF/F alone. For responses at
unknown times use `Eventfinder` or `Eventfinder2D`; for a map of whether pixels
respond use `PixelStimLogic`. Subtract the background first; bleaching and
movement are `Detrend`'s job. It refuses an item of 10 frames or fewer, and a
run in which no AP has both its windows inside the movie.

**Choosing the parameters.** The AP times are `ap_times` (ms), detected on an
electrophysiology channel with the dialog's timing tool, or a regular train
`tAP1`, `frequency`, `nAP`. `Kd` (or `koff_I` / `kon_I`), `gamma` and `hill`
come from the indicator; the defaults are OGB-1's. `X0` is the resting
concentration: a number, or a map through `X0_item` when one exists. The
windows (`AP_shift`, `peak_bin`, `base_shift`, `base_bin`, `rest_window`) are
placed by eye on the bands the dialog draws over the trace — the peak and the
baseline window by a drag round any AP (below); the rest window
must be a quiet stretch before the train. `reduce` is `mean` for a window
placed on the peak and `peak` for a brief transient. The rest are in the
*Parameter reference* below.

**What you get, and how to read it.** Two items: `<item>_ytfit`, the summary
map (the mean over the APs), and `<item>_ytfit_ap`, with one T sample per AP;
the planes are listed under *Output* above. Concentrations are in the unit of
`Kd`. The note gives the indicator, the AP times and every warning. Three
readings go wrong. A NaN in `tau_rise` or `tau_decay` means the fit did not
determine it; read a τ map only where `z` is high. With `reduce: peak` the
reading is biased up by the noise's maximum; `z` accounts for it and `dF` does
not. On an item with no frame time and no `time_scale`, 1 ms per frame is
assumed, and the note warns.

**The fitted curve, saved with the result** *(0.2.181, increment 94; Kai: "the fitting analysers need to produce the fitted curve").* The dialog's **Save fit curve** box (in the button row; on by default, and the setting is kept for the session) saves the curve behind the readout's numbers as a third item beside the two results, `<name>_ytfit_fit` (none when no AP's fit converged): the region's trace (`data`) and the fitted rise-and-decay of every AP over its fit interval (`model`, NaN where nothing was fitted), as named columns against t (ms, or frames). In the viewer it is a curve item — one trace per column, the `model` column drawn over the data — and in the metadata `root|result|YTfit|fit_curve` = 1 marks it; it is the fit of the **region** the readout fitted (the pixels the dialog pooled), not a per-pixel fit, and a batch run, which has no dialog, gives the maps only, and so does a result kept from a **Calculate** (Calculate, then Apply: that path does not save the curve). Untick the box for a run whose curve you do not need.

## The equation

The single-wavelength indicator (Grynkiewicz), with a Hill coefficient n:

    F = Fmin + (Fmax − Fmin)·S,   S = Xⁿ / (Xⁿ + Kdⁿ),   Fmin = Fmax / γ

Fmax follows from the **resting level** Frest at the resting concentration X0:

    Fmax = Frest / (1/γ + (1 − 1/γ)·S(X0))

and the concentration at any F inverts the curve:

    X = Kd·(S/(1 − S))^(1/n),   S = (F − Fmin)/(Fmax − Fmin)

For n = 1 this is the familiar `X = Kd·(F − Fmax/γ)/(Fmax − F)`. Because Fmax
is proportional to Frest, X depends only on the **ratio** F/Frest — hence the
scale invariance. Kd is given directly or as koff/kon (the rates as in
`op_YTfit.m`: 0.144 / 0.6 = 0.24 µM for OGB-1); γ is the dynamic range (≈ 6).

**Frest is measured** over the **rest window**: a quiet stretch before the
train, by default the 100 ms ending where AP 1's baseline begins, where X = X0
holds. It is *not* the baseline before each AP: inside a train the baseline
before AP k carries the accumulation of APs 1…k−1. Measured on an OGB-1 4-AP
line scan at 20 Hz: Fbase 1.09 → 1.50 (F/F₀) across the train; treating each
baseline as "rest" read every AP as 0.03 µM, where the resting-referenced
peaks grow 0.034 → 0.071 µM and the baselines (`Cabase`) 0.024 → 0.060 µM.
A *fixed* Frest (1 for F/F₀ input) is what 1.1.0 did and is kept for stored
runs; measured is the default.

**X0** is one number, or per element from a **map item** of the same XY: a
FLIM-derived resting [Ca²⁺] map (Kai, 2026-09-26: "when we have images of
multiple structures — bouton, spine, soma — we will start using the FLIM
derived concentration map; when FLIM is not present, we revert to constant
C0"). An element whose map value is missing or ≤ 0 falls back to the scalar;
the note counts them. A higher X0 puts the dye nearer saturation at rest, so
Fmax is *lower* for the same Frest and the same ΔF reads a *higher* ΔX.

## The windows

All times are in **ms** and relative to each AP:

| window | frames whose time lies in… | readout |
|---|---|---|
| peak | [AP_shift, AP_shift + peak_bin] | the mean, or the maximum (*peak*) |
| baseline | [base_shift − base_bin, base_shift] — **before** the AP | the mean |
| rest | the `rest_window` ms ending where AP 1's baseline begins (or an explicit `rest_range`) | Frest = the mean; noise = the per-frame SD |

The baseline placement is `op_YTfit.m`'s. 1.1.0 read [base_shift, base_shift
+ base_bin] = [−4, +2] ms with the defaults — a window that straddles the AP
and reads the rise as baseline; measured on the same scan, per-AP dF/Fbase
0.115 / 0.096 / 0.164 / 0.152 against 0.113 / 0.184 / 0.078 / 0.068 for the
pre-AP window.

The **AP times** come from the item's frame time (the TEMPORAL calibration;
`time_scale` overrides it; an uncalibrated item given no `time_scale` is read
at 1 ms per frame, and the note warns): either an
explicit list — the dialog's timing tool detects them on an
**electrophysiology aux channel** (or the image mean, or an ASCII trace) with
the core peak finder, and *← from timing* fills the list — or a regular train
`tAP1`, `frequency`, `nAP`.

The **noise** is the per-frame SD over the rest window, taken from the
frame-to-frame differences so a slow drift does not count (measured on a
770-frame stretch with a 7 % ramp and a shutter transient: 0.121 by the
differences, 0.213 by a plain SD). From it: `z` = (Fpeak − Fbase) over the
noise of the two window means; the delta-method SEs of dF/Fbase and Xpeak
(Frest's own SE enters when it is measured).

## The peak readout

`mean` reads the window's mean — the sustained level, and the honest choice
when the window is placed on the peak. `peak` reads the window's **maximum**
sample: the amplitude of a brief transient, but biased *up* by the noise's
expected maximum — E[max of 10 samples] ≈ +1.5 σ, and on a 1 ms line scan the
per-pixel per-line noise is 0.47 F/F₀ units, so a single pixel's `peak` reads a
0.12 F/F₀ transient as 0.20 µM against 0.06 µM by the mean. `dF` shows what was
read; `z` judges it against the exact null of a maximum (the equivalent normal
quantile of its tail, as PixelStimLogic's peak readout) so a quiet element
still reads z ≈ 0.

## The kinetics

Per AP a bounded Levenberg–Marquardt fit (the shared `math/fit` backend) of

    F(t) = Fbase + A·(1 − e^{−u/τrise})·e^{−u/τdecay},   u = t − t0 ≥ 0

over the interval from the AP to the next one (or `fit_window` ms), on the
element-APs whose transient the noise cannot explain (z ≥ 2). A τ is reported
only when the fit **determines** it: SE(ln τ) below `se_max` (0.5 ≈ ±50 %),
not at a bound, τrise at least 0.3 frame; otherwise NaN. `t_peak` is the
fitted time to peak after the AP. On the OGB-1 bouton scan nothing is
determined — the rise is ~1 ms under a 1 ms line time and the 50 ms between
APs at 20 Hz does not hold a 60 ms decay at that SNR — and the planes say so
rather than printing a number. Measured on synthetic traces at the frame
times of the intended sensors: an iGluSnFR-like τrise 3 ms / τdecay 40 ms at
1 ms frames and noise 5 % comes back 3.8 / 38; a K⁺-sensor-like 200 ms / 2 s
at 30 ms frames comes back 217 / 1936; a 1 ms rise at 1 ms frames reads NaN
while its 60 ms decay reads 56 (noise 2 %). A quiet element-AP passes z ≥ 2 by
chance 2.3 % of the time and a chance τ then survives the SE criterion in
about a fifth of those (22 of 5000 on the line scan), so read a τ map where z
is high.

## Pooling and restriction

`bin_radius` (and `bin_x` / `bin_y` / `bin_z`) sums each element's trace over
its neighbourhood before reading — full resolution kept, as dF_R's bin; with a
measured Frest the sum reads like a mean. On the 1 ms line scan the per-pixel
z is ≈ 0.5 per AP, 0.8–1.5 pooled over 5–9 pixels, and 3–5 on the 37-pixel
bouton mean — so for a single bouton, **extract the ROI first** (ROI Extract →
a trace) and run YTfit on the trace, or pool. `rois` restricts the run to the
selected regions (outside → NaN). SPC data is read through the photon counts
per element per frame.

## The dialog

Left, the indicator (species, Kd or koff/kon, γ, Hill n, X0 as a number or a
map item of the same XY, Frest measured or fixed), the APs (the explicit list
and *← from timing*, or the regular train), the windows, the readout, the rest
window, the frame time (from the axis, or overridden), the kinetics and the
pooling. The **peak** and **baseline windows** are range rows of their start
and end in ms from the AP (the peak's 4 – 14, the baseline's −10 – −4 by
default), the length after them as the width; the recording keeps what it
always did (`AP_shift` = the peak window's start, `peak_bin` its length;
`base_shift` = the baseline window's end, `base_bin` its length). Type a start
or an end, or press the row's **P** and drag on the timing trace round any AP:
the window is taken as its offsets from that AP (for the peak window the last
AP before the drag's middle, for the baseline the first after it), and every
AP reads it. Under them the **live readout**: the ROI manager's selected region
(or the whole image) as a mean trace through the op's own core — per AP
Fpeak, Fbase, dF/Fb, Xpeak, Xbase, z, τrise, τdecay — the numbers Apply writes
per element (with the scalar X0; the map applies on Apply). Right, the shared
timing tool with the baseline (blue), peak (amber) and rest (grey) windows as
bands on the ephys / mean-T trace. **Calculate** shows the summary map and the
per-AP item in the pane; **Apply** writes them.

## Parameters

`ion`; `kd_mode` (`kon_koff` | `Kd`), `kon_I`, `koff_I`, `Kd`, `gamma`,
`hill`; `X0`, `X0_item`, `X0_plane`; `Frest` (0 = measured); `ap_times` (ms) or
`tAP1`, `frequency`, `nAP`; `AP_shift`, `peak_bin`, `base_shift`, `base_bin`;
`reduce` (`mean` | `peak`); `time_scale` (0 = the axis); `rest_window`,
`rest_range`; `fit_kinetics`, `fit_window`, `se_max`; `bin_radius`, `bin_x`,
`bin_y`, `bin_z`; `column`; `rois`. Every one is documented in the op's help
(the dialog's *?*), per key.

**A stored 1.1.0 run** (`Ca0`, a fixed `Frest`, `time_scale` in ms/frame, no
kinetics) restores as the same numbers with Frest fixed; its baseline window
now sits before the AP (the restore note says so). Its six summary planes keep
their names and order.

<!-- examples:begin YTfit -->
## Worked examples on the template data kit: YTfit

No worked example on the kit yet.

<!-- examples:end YTfit -->










<!-- parameters:begin YTfit -->
## Parameter reference: YTfit 2.0.1

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `AP_shift` | number | `4` |  | Peak window start after the AP (ms) |
| `Frest` | number | `0.0` |  | Resting fluorescence: 0 = measured over the rest window; > 0 = this fixed value (1.1.0: 1 for F/F0 input) |
| `Kd` | number | `0.24` |  | Dissociation constant, in the concentration unit (kd_mode = Kd) |
| `X0` | number | `0.02` |  | Resting concentration (the unit of Kd); the value where no map applies |
| `X0_item` | integer | `-1` |  | ItemID of a resting-concentration MAP (e.g. FLIM-derived); -1 = the scalar X0 everywhere |
| `X0_plane` | integer | `0` |  | The plane (parameter index) of the map item that holds the concentration |
| `ap_times` | array of number | none |  | AP / stimulus times (ms); when given they replace tAP1, frequency and nAP |
| `base_bin` | number | `6` |  | Baseline window length (ms), ending at base_shift |
| `base_shift` | number | `-4` |  | Baseline window END relative to the AP (ms; negative = before it) |
| `bin_radius` | integer | `0` |  | Neighbourhood pooling radius (XY isotropic): the trace is summed over the centred (2r+1)^2 window before reading — full resolution kept |
| `bin_x` | integer | `0` |  | Anisotropic pooling half-width along X (overrides bin_radius for X) |
| `bin_y` | integer | `0` |  | Anisotropic pooling half-width along Y |
| `bin_z` | integer | `0` |  | Pooling half-width along Z |
| `column` | integer | `-2` |  | A non-temporal inner axis: -2 auto (parameter -> plane 0, TCSPC -> sum), -1 sum, >= 0 that plane |
| `fit_kinetics` | boolean | `true` |  | Fit the rise / decay per AP |
| `fit_window` | number | `0.0` |  | How long after each AP the kinetics fit reads (ms); 0 = up to the next AP or the end |
| `frequency` | number | `20` |  | AP train frequency (Hz) |
| `gamma` | number | `6.0` |  | Dynamic range Fmax/Fmin of the indicator |
| `hill` | number | `1.0` |  | Hill coefficient of the binding curve (1: one site) |
| `ion` | string | `"Ca"` |  | The species the indicator reports; names the concentration planes (Ca -> Capeak, dCa_free, Cabase) |
| `kd_mode` | string | `"kon_koff"` | `kon_koff`, `Kd` | Kd from the on/off rates (koff/kon) or given directly |
| `koff_I` | number | `0.144` |  | Indicator off-rate (per ms); Kd = koff/kon |
| `kon_I` | number | `0.6` |  | Indicator on-rate (per concentration unit per ms) |
| `nAP` | integer | `1` |  | Number of APs in the train |
| `peak_bin` | number | `10` |  | Peak window length (ms) |
| `reduce` | string | `"mean"` | `mean`, `peak` | Peak window readout: the mean, or the maximum sample |
| `rest_range` | array of number | `[0,0]` |  | An explicit rest window [lo, hi] ms (used when hi > lo) |
| `rest_window` | number | `100` |  | Rest window length (ms) ending where AP 1's baseline begins: Frest and the noise |
| `rois` | array | none |  | Restrict to these ROIs (outside -> NaN) |
| `se_max` | number | `0.5` |  | A tau is reported when the SE of ln(tau) is below this (0.5 = about 50 % relative) |
| `tAP1` | number | `500` |  | Time of the first AP (ms) |
| `time_scale` | number | `0.0` |  | ms per frame; 0 = the item's frame time |
<!-- parameters:end YTfit -->

<!-- speed:begin YTfit -->
## Speed and threads

**Uses every compute thread** — the elements are shared among the threads.

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end YTfit -->

**A missing sample** is left out of the binned pool *(2.0.1)*: the sum of the window's measured samples, missing when it measured none.

## Design & implementation

*(bug-fixed 2026-06-05; fine pass — peak reduce 2026-06-08; rebuilt 2.0.0 in
§3.6 increment 50, 2026-09-26; 2.0.1 (149b2): the binned pool leaves a missing sample out)*

**Core.** `core/include/fimas/ops/indicator_transient.h` — `Indicator`
(`fmax_of`, `x_of`, `x_of_ratio`, `saturation`), `Params`, `resolve` (the
windows onto the frame axis, the rest window, the warnings), `analyse` (one
element: the per-AP `APResult`s and the `Summary`), `fit_kinetics` (the LM
fit and the determinability rules), `planes_of` / `write_per_ap` /
`write_summary`, `describe`. Shared by the op and the dialog, so the live
readout and Apply compute the same numbers. The peak readout's z reuses
`ops/stim_response.h`'s exact maximum null.

**Op.** `core/src/plugins/ytfit_operation_plugin.cpp` (2.0.0): the source
(ND, a binned scatter table, or SPC counts per frame), `NeighbourhoodView`
pooling, `AxisSampler` along T, the X0 map, `parallel_rows`, two outputs
through `finish_op_multi`, a note (the resolved protocol, the indicator, the
map, the AP times, how many τ were determined, the warnings). A 1.1.0
recording is recognised by the absence of the 2.0.0 keys `X0`, `rest_window`,
`ap_times`, `kd_mode` and `fit_kinetics`: Frest fixed, 1 ms/frame, no kinetics.

**Dialog.** `tools/fimas_viewer/src/ytfit_dialog.{h,cpp}` on the §8 analyser
frame with the shared `StimTimingTool` (prefix `ytfit`); `load_params` is the
exact inverse of `build_params` and returns false on a partial restore (a map
item that is gone; the axis frame time on an item without one).

**Measured** (the OGB-1 4-AP line scan, Df0001, 0.9975 ms lines, 125 px):
scale invariance (raw F vs F/F₀: dF/Fb 0.113 both, Xpeak 0.0340 vs 0.0339);
per-AP Xpeak 0.034 / 0.050 / 0.063 / 0.071 µM and Xbase 0.024 / 0.031 /
0.052 / 0.060 on the bouton mean, z 3.0 / 5.3 / 2.7 / 2.5 (mean readout; peak:
2.0 / 3.2 / 2.8 / 1.6); noise 0.079 F/F₀ per line on the mean, 0.47 per
pixel; the op on 625 elements × 1002 frames × 8 AP times in 0.1 s (the
kinetics gate skips the quiet ones; 1.1 s without it).

**Tests.** `tests/core/test_ytfit.cpp` (16): canApply; the 1.1.0 recording
and its six planes; `peak` = the window max; the equation (Hill 1 closed form,
Hill 2 round trip, Kd == koff/kon); scale invariance under noise; the baseline
window before the AP; the per-AP item, Xbase accumulation, facilitation, the
summary as the mean, `ion` naming; the kinetics determined or NaN; z and the
SEs from the rest window; the X0 map (values, fallback, the wrong size);
explicit AP times and the time base; pooling; ROI restriction; SPC == ND;
help headings per schema property; the kinetics parameters rebuild the fitted
curve the dialog saves (increment 94).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
