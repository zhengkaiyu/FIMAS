# Fluorescence correlation spectroscopy (FCS)

**What it does.** The autocorrelation of the photon stream, g(τ) = ⟨I(t) I(t + τ)⟩ / ⟨I⟩², over a quasi-logarithmic ladder of lags, computed directly on the arrival times and normalised so that an uncorrelated stream is 1 at every lag.

**When to use it.** Molecules diffusing through a focus, blinking, any fluctuation of the intensity in time: the amplitude g(0⁺) − 1 = 1 / N gives the number of molecules, the decay their residence time (τ_D = w² / 4D for free diffusion). The op gives the curve and, with `fit_model` (`fcs_diff3d`, `fcs_diff3d_triplet`, `fcs_anomalous`), the fit as well: N, τ_D and the rest with their standard errors, the model drawn over the curve, and D from the beam waist (`fit_w0_um`).

**Output.** A curve (`<item>_fcs`): g (or g − 1 with `subtract_one`) against τ, seconds when the clock is known. The number of lags, their range and the value at the shortest lag are in the note and under `root|result|FCS|…`.

**Parameters.** The Help panel (F1) has each in full, with the measurements behind the defaults.

| parameter | default | what it is |
|---|---|---|
| `channel` | -1 | -1 = all; >=0 = one detector channel |
| `channels_per_octave` | 16 | Multi-tau channels per register (B) |
| `fit_model` | `none` | Fit a diffusion model to the curve: none, free 3-D diffusion, with triplet blinking, or anomalous. Adds a `model` column and the fitted numbers |
| `fit_w0_um` | 0.0 | Beam waist (1/e^2 radius, um): with a clock the fit also gives D = w0^2 / (4 tau_D) in um^2/s; 0 = tau_D only |
| `gate_bins` | — | Optional micro-time gate [lo, hi] in TCSPC bins |
| `min_lag_ticks` | 1 | Finest lag quantum in macro ticks |
| `n_octaves` | 24 | Max registers; lag width doubles each (stops at data end) |
| `subtract_one` | false | Output g(tau)-1 (fluctuation ACF) instead of g(tau) |
| `tick_seconds` | 0.0 | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's note gives the range and how many photons were in it. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** The noise of a point is about 1 / √(photon pairs at that lag) — large at the shortest lags of a dim stream. On one detector the shortest lags carry afterpulsing (a rise) and dead time (a dip): use FCCS on two detectors for both, or FLCS for the afterpulsing. Lags beyond a tenth of the recording are from a handful of stretches: noise.

## At a glance

**What it is for.** The autocorrelation curve g(τ) of a photon stream, on a quasi-logarithmic ladder of lags. It takes photon (SPC) event data only, and gives the curve — and fits a diffusion model to it when asked (`fit_model`; since 0.2.180 — until then CurveFit, a separate step, now retired).

**When to use it — and when not.** *When to use it* above covers the cases. On one detector the shortest lags also carry afterpulsing (a rise) and dead time (a dip): use `FCCS` on two detectors for both, or `FLCS` on data with a TCSPC axis for the afterpulsing. For the number of molecules and the diffusion time, set `fit_model`: `fcs_diff3d` for free diffusion, `fcs_diff3d_triplet` when the shortest lags show blinking, `fcs_anomalous` for hindered diffusion (α < 1). The fit is seeded from the curve's shape and needs no guess; the focus's axial-to-radial ratio is fixed at κ = 5. With the beam waist `fit_w0_um` (µm, a calibration of the microscope) and a clock, D = w0² / (4 τ_D) in µm²/s is given too. The operation refuses data that is not a photon stream, a time range or region that holds no photon, and a stream with too few photons or too short a span to give one point. The reason is shown where the operation was run.

**Choosing the parameters.** The defaults give the full curve at the clock's own resolution. `subtract_one` gives g − 1, which decays to 0; the fit takes either (its G_inf is the level the curve decays to). `channel` selects one detector. `channels_per_octave` (default 16) trades resolution for noise: more gives a finer curve with noisier points. `min_lag_ticks` above 1 starts the curve later and makes every lag that many times longer. `gate_bins` keeps the photons in a range of TCSPC bins, for example those after the instrument response to reject scatter. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One curve, `<item>_fcs`: g (or g − 1) against τ, in s when the clock is known and in ticks otherwise; with a fit, two columns, `g` and `model` (the fitted curve at every lag — the Event Analyser draws it over the data). The note gives the number of lags, their range, the value at the shortest lag, the clock's source and the fit (each parameter ± its standard error, τ_D and τ_T in the curve's unit, the reduced χ², D when the waist is given); the metadata carries `root|result|FCS|lags`, `tau_first`, `tau_last`, `g_first`, `tick_seconds` and, with a fit, `fit_ok`, `fit_N`, `fit_N_se`, `fit_tau_D`, … `fit_chi2`, `fit_iters`, `fit_D_um2_s`. A fit that does not converge, or a curve with no more points than the model has parameters, leaves the curve alone and the note says why (`fit_ok` 0). A table whose photons are not in arrival order is put in order first, and the note says so. Three readings go wrong. An uncorrelated stream reads 1 at every lag, not 0. The amplitude g(0⁺) − 1 is 1 / N, so the dilute sample has the larger amplitude. Lags beyond about a tenth of the recording are noise, and so are the shortest lags of a dim stream (see *Tips* above).

<!-- examples:begin FCS -->
## Worked examples on the template data kit: FCS

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f10_stream_steady.fimas`, item `steady_stream`** (a steady (Poisson) photon stream, 200 000 photons at a mean gap of 7.3 ticks of 50 ns: no correlation, Q = 0)

```json
{}
```

no correlation: g = 1 at every lag. It returns: the result's `g_first` = 1 (within 0.03); the median = 1 (within 0.01).

**`f11_stream_diffusion.fimas`, item `diffusion_stream`** (photons from molecules diffusing through a Gaussian focus: a correlation curve with known N and tau_D)

```json
{"subtract_one":true}
```

the correlation amplitude at the shortest lag is 1/N - 1/M (tau << tauD). It returns: the result's `g_first` = 0.47681 (within 0.04).

**`f15_stream_blinking.fimas`, item `blinking_two_detectors`** (a blinking signal split at random onto two detectors: G - 1 = exp(-2 k tau), k = 0.005 per tick, in the auto- and the cross-correlation)

```json
{"subtract_one":true,"channel":0}
```

one detector's autocorrelation shows the same amplitude. It returns: the result's `g_first` = 0.99 (within 0.15).

<!-- examples:end FCS -->










<!-- parameters:begin FCS -->
## Parameter reference: FCS 2.1.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `channel` | integer | `-1` |  | -1 = all; >=0 = one detector channel |
| `channels_per_octave` | integer | `16` |  | Multi-tau channels per register (B) |
| `fit_model` | string | `"none"` | `none`, `fcs_diff3d`, `fcs_diff3d_triplet`, `fcs_anomalous` | Fit a diffusion model to the curve: none, free 3-D diffusion, with triplet blinking, or anomalous. Adds a `model` column and the fitted numbers |
| `fit_w0_um` | number | `0.0` |  | Beam waist (1/e^2 radius, um): with a clock the fit also gives D = w0^2 / (4 tau_D) in um^2/s; 0 = tau_D only |
| `gate_bins` | array of integer | none |  | Optional micro-time gate [lo, hi] in TCSPC bins |
| `min_lag_ticks` | integer | `1` |  | Finest lag quantum in macro ticks |
| `n_octaves` | integer | `24` |  | Max registers; lag width doubles each (stops at data end) |
| `subtract_one` | boolean | `false` |  | Output g(tau)-1 (fluctuation ACF) instead of g(tau) |
| `tick_seconds` | number | `0.0` |  | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end FCS -->

<!-- speed:begin FCS -->
## Speed and threads

**Uses every compute thread** — the multi-tau correlation is shared among the threads (the registers' merge runs on one core).

Measured (0.9.6, `bench.bat`, the fastest of three runs) on a laptop with 14 hardware threads: 10 million photons: 0.89 s on one thread, 0.29 s on 14 (3.0×). On a workstation with 16 cores (32 hardware threads): 0.83 s on one thread, 0.27 s on 32 (3.1×).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end FCS -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section)*

**Purpose.** The normalised multi-tau autocorrelation of a photon stream.

**Inputs / outputs.** Input: SPC (two photons at least). Output: ND, SPATIAL_FAST (τ, non-uniform), g; with a fit a PARAMETER axis of two columns, `g` and `model`.

**Algorithm.** `events::correlate_multitau`: the arrival times as base-resolution bin indices; per octave the bins doubled (run-length-encoded occupied bins), `channels_per_octave` lags in the first register and half as many in each next; C(d) by a two-pointer walk; the symmetric normalisation g = C (M − d) / (N_left N_right). O(B·N) over the photons — no trace is materialised.

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable (`canApply` answers by kind). 

**The clock** (shared, `event_op_common.h` `event_selection` → `event_clock`): `tick_seconds` if given; else the file's own macro clock (`root|set_file|macro_clk_ns` of a B&H `.spc`, `root|header|sync_rate_Hz` of a PicoQuant `.ptu` — the lookup SpcToScatter uses); else acquisition time / the photons' tick span; else ticks. The note names the source. Before 2.0.0 only the third rule existed: a stream covering half its collection time got ticks twice their length.

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("B=16 oct=24 ch=all" for the defaults). Through a trial set `tick_seconds` is resolved once, on the first trial. The result's note says what was done and the headline numbers are in its metadata under `root|result|FCS|…`.

**Edge cases.** Fewer than two photons, or a stream too short for one register: refused. A fit that cannot happen (unknown model, too few points, no convergence) is said in the note; the curve is given regardless.

**The fit (2.1.0, increment 93).** `corr_fit` in `event_op_common.h`, shared with FCCS and FLCS: the FitModel registry's FCS models (`math/fit/models/fcs_models.h`, Krichevsky & Bonnet 2002: the 3-D Gaussian focus with κ = 5, the triplet factor, the anomalous exponent) through the bounded weighted Levenberg–Marquardt of `math/fit/lm.h`, seeded from the curve's amplitude, baseline and half-drop lag, standard errors from the covariance at the solution. Unit weights (the curve is normalised). The fitted model is written at every lag as the `model` column; D = w0² / (4 τ_D) only on a clock (τ_D in seconds). Off (`none`) nothing is computed and the output is 2.0.0's. Until 93 the fit was the generic CurveFit operation (a `model` parameter, a 1-D parameter table as its result), retired then: the one use it had was this, and a batch step that names it is refused with that said (`retired_ops.h`).

**Performance.** O(B·N); working memory is photon-count sized.

**Tests.** `tests/core/test_fcs.cpp`: uniform and Poisson engines flat, clustered bunched; `EqualsTheBruteForceCorrelationAtSingleTickLags` (the op against a brute-force sum over the counts per tick, to 2·10⁻⁶); `ASteadyStreamIsOneAtEveryLag`; `RecoversNumberAndDiffusionTimeOfSimulatedDiffusion` (64 molecules in a closed periodic box ten beam waists wide through a Gaussian focus: N within 13 %, τ_D within 27 %; at m64a, 16 molecules in a box five waists wide, 24 populations 0.976–1.061 and 0.939–1.157). `FitModelFitsTheCurveItMakes` (off: one column; on: the same curve bit for bit, the model column within 0.15 / N RMS of it over 10 τ_D, N within 10 % and τ_D within 15 % of the truth from the metadata, the note), `FitWithTheBeamWaistGivesD` (D = w0² / (4 τ_D) on a clock; in ticks no D and the note says so), `AFitThatCannotHappenIsSaidNot` (two lags for a five-parameter model; an unknown model). `test_fcs_models.cpp`: the fit models on exact curves.

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** Only the lag axis in seconds, and only for a file that records its macro clock and whose photons do not span the acquisition time. The values of the curve are unchanged. The correlator is unchanged — measured, not assumed: equal to a brute-force correlation at single-tick lags; on simulated 2-D diffusion (64 molecules, 10⁶ ticks, 24 seeds) N 1.013 × [0.97, 1.04] and τ_D 1.007 × [0.91, 1.09] the truth; a steady stream flat within its counting noise. With 8, 4 and 2 channels per octave τ_D read 1.037, 1.048, 1.058 × (16: 1.037, the same 8 seeds). The lag axis is on the file's macro clock; the note and metadata; `help_text`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
