# Lifetime-filtered correlation (FLCS)

**What it does.** FCS in which every photon is weighted by a filter of its micro (TCSPC) time (Böhmer et al. 2002): the weights that, summed over the photons, count one decay shape and cancel the others — so the weighted correlation is the correlation of that origin alone.

**When to use it.** Default (no `patterns`): the fluorescence without the flat background — the autocorrelation free of the afterpulsing rise a single detector puts on FCS's shortest lags. With `patterns` (the decay of each species, measured on pure samples): one curve per species of a mixture.

**Output.** A curve (`<item>_flcs`), one column per species with `patterns`. Each species' share of the photons (`fraction0` …; in the default mode `flat_share_max`), the filters' condition number and the lags are in the note and under `root|result|FLCS|…`.

**Parameters.** The Help panel (F1) has each in full, with the measurements behind the defaults.

| parameter | default | what it is |
|---|---|---|
| `channel` | -1 | -1 = all; >=0 = one detector channel |
| `channels_per_octave` | 16 | Multi-tau channels per register (B) |
| `fit_model` | `none` | Fit a diffusion model to the curve (to each species' curve with patterns): none, free 3-D diffusion, with triplet blinking, or anomalous. Adds a model column per fitted curve and the fitted numbers |
| `fit_w0_um` | 0.0 | Beam waist (1/e^2 radius, um): with a clock the fit also gives D = w0^2 / (4 tau_D) in um^2/s; 0 = tau_D only |
| `min_lag_ticks` | 1 | Finest lag quantum in macro ticks |
| `n_octaves` | 24 | Max registers; lag width doubles each |
| `patterns` | — | Optional N x n_micro reference decay patterns; enables multi-species output (one filtered g(tau) per pattern). Absent => signal-vs-flat afterpulse removal. |
| `subtract_one` | false | Output g(tau)-1 instead of g(tau) |
| `tick_seconds` | 0.0 | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's note gives the range and how many photons were in it. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** The default mode needs a decay that is not flat over the TCSPC range. A species with no photons to its name (a share within 3 SE of 0) has no curve — its column is blank. Patterns must be measured with the same TCSPC settings.

## At a glance

**What it is for.** A correlation curve as `FCS` gives, with every photon weighted by a filter of its micro (TCSPC) time, so that the curve is that of one decay shape alone. It takes photon (SPC) event data with a TCSPC axis.

**When to use it — and when not.** The two modes are in *When to use it* above. Without a TCSPC axis the operation is not applicable: use `FCS`, or `FCCS` on two detectors to be rid of afterpulsing. The operation refuses decay shapes it cannot separate: a measured decay that is flat over the TCSPC range in the default mode, or two patterns of one shape. It also refuses a pattern whose length is not the number of TCSPC bins, a selected channel with no photon, and a time range or region that holds no photon. The reason is shown where the operation was run.

**Choosing the parameters.** `patterns` decides the mode. Leave it out to separate the measured decay from a flat background. To separate species, give one decay per species, measured on pure samples with the same TCSPC settings. Each pattern is a list with one value per TCSPC bin, at any scale. `channel` selects one detector. `subtract_one` gives g − 1. The lag ladder is the one of `FCS`. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One item, `<item>_flcs`: a curve against τ, in s when the clock is known and in ticks otherwise, with one column per species (`species0`, `species1`, …) when several patterns are given. With `fit_model` (since 0.2.180; until then CurveFit, one column at a time) every curve is fitted to a diffusion model as FCS's is: in the default mode a `model` column beside `g` and the numbers under `root|result|FLCS|fit_…`; with patterns a `species0 model` column after the species for each species whose fit converged, and the numbers per species (`fit_species0_ok`, `fit_species0_N`, `fit_species0_tau_D`, …). A blank species is not fitted. See the FCS manual for the models. The note and the metadata carry `root|result|FLCS|lags`, `cond` and `tick_seconds`, with each species' share of the photons (`fraction0`, `fraction1`, …) or, in the default mode, `flat_share_max`. A table whose photons are not in arrival order is put in order first, and the note says so. Two readings go wrong. `flat_share_max` is the most the flat part can be, not a measured background share. A blank column is a species with no photons to its name (a share within 3 standard errors of 0), and the note says so.

<!-- examples:begin FLCS -->
## Worked examples on the template data kit: FLCS

No worked example on the kit yet.

<!-- examples:end FLCS -->










<!-- parameters:begin FLCS -->
## Parameter reference: FLCS 2.1.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `channel` | integer | `-1` |  | -1 = all; >=0 = one detector channel |
| `channels_per_octave` | integer | `16` |  | Multi-tau channels per register (B) |
| `fit_model` | string | `"none"` | `none`, `fcs_diff3d`, `fcs_diff3d_triplet`, `fcs_anomalous` | Fit a diffusion model to the curve (to each species' curve with patterns): none, free 3-D diffusion, with triplet blinking, or anomalous. Adds a model column per fitted curve and the fitted numbers |
| `fit_w0_um` | number | `0.0` |  | Beam waist (1/e^2 radius, um): with a clock the fit also gives D = w0^2 / (4 tau_D) in um^2/s; 0 = tau_D only |
| `min_lag_ticks` | integer | `1` |  | Finest lag quantum in macro ticks |
| `n_octaves` | integer | `24` |  | Max registers; lag width doubles each |
| `patterns` | array of array | none |  | Optional N x n_micro reference decay patterns; enables multi-species output (one filtered g(tau) per pattern). Absent => signal-vs-flat afterpulse removal. |
| `subtract_one` | boolean | `false` |  | Output g(tau)-1 instead of g(tau) |
| `tick_seconds` | number | `0.0` |  | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end FLCS -->

<!-- speed:begin FLCS -->
## Speed and threads

**Runs on one core** — the lifetime-filtered correlations are computed on one core. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end FLCS -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section)*

**Purpose.** Species-resolved autocorrelation of the photon stream (all detector channels, or one) by statistical lifetime filtering.

**Inputs / outputs.** Input: SPC with a TCSPC axis. Output: ND, SPATIAL_FAST (τ) [× PARAMETER (species, then the fitted species' models)], g. The fit (2.1.0, increment 93) is FCS's `corr_fit`, shared, run per curve; off (`none`) the output is 2.0.0's.

**Algorithm.** `events::flcs_filters`: F = (MᵀWM)⁻¹MᵀW with M the normalised patterns and W = 1 / the measured decay; default patterns: the measured decay and a flat one. `events::correlate_multitau_weighted` per output species (the FCS correlator with a per-photon weight). Share of species j: Σ_t f_j(t) I(t) / photons, SE √(Σ f_j² I) / photons.

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable (`canApply` answers by kind). 

**The clock** (shared, `event_op_common.h` `event_selection` → `event_clock`): `tick_seconds` if given; else the file's own macro clock (`root|set_file|macro_clk_ns` of a B&H `.spc`, `root|header|sync_rate_Hz` of a PicoQuant `.ptu` — the lookup SpcToScatter uses); else acquisition time / the photons' tick span; else ticks. The note names the source. Before 2.0.0 only the third rule existed: a stream covering half its collection time got ticks twice their length.

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("ch=all species=signal/bg B=16 oct=24" for the defaults). Through a trial set `tick_seconds` is resolved once, on the first trial. The result's note says what was done and the headline numbers are in its metadata under `root|result|FLCS|…`.

**Edge cases.** Patterns of the wrong length: refused. A condition number of 10¹² or more (two patterns of one shape; a flat decay in the default mode): refused. A species within 3 SE of no photons: its column NaN and said. In the default mode the "signal" pattern is the measured decay, flat part included, so the two shares cannot be told apart: `flat_share_max` (the emptiest TCSPC bin taken as all background) is given instead.

**Performance.** O(B·N) per species.

**Tests.** `tests/core/test_flcs.cpp`: filters orthonormal, weighted reduces to unweighted, an indicator filter isolates a sub-stream, shapes; `FitModelFitsEverySpeciesCurve` (diffusing molecules with a decaying pattern among a steady flat background: species0's fit reads N within 20 % and τ_D within 25 %, its model column within 0.25 / N RMS of its curve, the columns and the per-species keys), `FitModelOnTheOneCurve` (the default mode: `g` and `model`, the numbers unprefixed); `TheDefaultModeRemovesAfterpulsing` (g − 1 over the first four lags: FCS over 0.03, FLCS under 0.02; populations 0.042–0.056 and −0.007–0.008); `PatternsSeparateABlinkingSpeciesFromASteadyOne` (FCS 0.22, FLCS 0.89 ± 0.11 and under 0.03, shares 0.5 ± 0.03); `ASpeciesWithNoPhotonsHasNoCurveAndLikePatternsAreRefused`.

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** The lag axis in seconds (as FCS); a species with no photons is blank where it was noise over ~0; patterns that cannot be separated (condition number from 10¹²) are refused where they gave a curve. What the op is for is now measured: 3 % afterpulses 0.051 → 0.004; a blinking species mixed with a steady one 0.227 in FCS, 0.901 and 0.0015 with their patterns. The shares and the condition number in the note and metadata; an absent species blank instead of noise over ~0; the condition number enforced (it was printed); the clock (the schema said "0 ⇒ ticks": it derived); `help_text`.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
