# Fluorescence cross-correlation (FCCS)

**What it does.** The correlation of the photons of one detector with those of another, g_AB(τ) = ⟨I_A(t) I_B(t + τ)⟩ / (⟨I_A⟩⟨I_B⟩), on FCS's lag ladder and normalisation: 1 at every lag when the two are uncorrelated.

**When to use it.** Two colours: a curve above 1 means the two labelled species move together (bound, or on one particle). One colour split onto two detectors: the diffusion curve without the detectors' own afterpulsing and dead time at the shortest lags.

**Output.** A curve (`<item>_fccs`): g_AB (or g_AB − 1) against τ. The lags are positive (B after A); swap the channels for the other order. Note and `root|result|FCCS|…` as FCS.

**Parameters.** The Help panel (F1) has each in full, with the measurements behind the defaults.

| parameter | default | what it is |
|---|---|---|
| `channel_a` | 0 | First detector channel |
| `channel_b` | 1 | Second detector channel |
| `channels_per_octave` | 16 | Multi-tau channels per register (B) |
| `fit_model` | `none` | Fit a diffusion model to the cross curve: none, free 3-D diffusion, with triplet blinking, or anomalous. Adds a `model` column and the fitted numbers |
| `fit_w0_um` | 0.0 | Beam waist (1/e^2 radius, um): with a clock the fit also gives D = w0^2 / (4 tau_D) in um^2/s; 0 = tau_D only |
| `gate_bins` | — | Optional micro-time gate [lo, hi] in TCSPC bins |
| `min_lag_ticks` | 1 | Finest lag quantum in macro ticks |
| `n_octaves` | 24 | Max registers; lag width doubles each |
| `subtract_one` | false | Output g_x(tau)-1 instead of g_x(tau) |
| `tick_seconds` | 0.0 | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's note gives the range and how many photons were in it. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** Spectral cross-talk from one colour into the other detector also gives a curve above 1: measure it on a single-colour sample first.

## At a glance

**What it is for.** The cross-correlation curve g_AB(τ) between the photons of two detector channels of one stream. It takes photon (SPC) event data with at least two detector channels.

**When to use it — and when not.** The two uses are in *When to use it* above. For the autocorrelation of one detector use `FCS`: equal `channel_a` and `channel_b` are refused. The bound fraction comes from the cross amplitude read against the two autocorrelation amplitudes, so run `FCS` on each channel as well. The operation also refuses data that is not a photon stream, a time range or region that holds no photon, and a channel with too few photons to give one point. The reason is shown where the operation was run.

**Choosing the parameters.** `channel_a` and `channel_b` are the two detectors (routing channels), 0 and 1 by default; take them from the instrument's routing. A gives the earlier photon of each pair and B the later, so the lags are positive: B after A. Swap the two for the other order; for a symmetric process the two curves are the same. `subtract_one` gives g_AB − 1, which decays to 0. The lag ladder (`channels_per_octave`, `min_lag_ticks`, `n_octaves`) is the one of `FCS`, with the same defaults. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One curve, `<item>_fccs`: g_AB (or g_AB − 1) against τ, in s when the clock is known and in ticks otherwise. The note names the two channels and gives the number of lags, their range, the value at the shortest lag and the clock's source; the metadata carries `root|result|FCCS|lags`, `tau_first`, `tau_last`, `g_first` and `tick_seconds`. With `fit_model` (since 0.2.180) the cross curve is fitted to a diffusion model as FCS's is — a second column `model` drawn over the curve, the numbers in the note and under `root|result|FCCS|fit_…` (`fit_ok`, `fit_N`, `fit_tau_D`, …, `fit_D_um2_s` with the beam waist `fit_w0_um` and a clock); the N of the cross curve is 1 / its amplitude, N_A·N_B / N_AB (N_A and N_B each channel's particles in the focus, N_AB the doubly-labelled ones; ideally overlapping foci, no cross-talk): the number of doubly-labelled particles only when every particle carries both labels. See the FCS manual for the models and how the fit is made. A table whose photons are not in arrival order is put in order first, and the note says so. Two readings go wrong. Uncorrelated detectors read 1 at every lag, not 0. A curve above 1 is not proof of binding: spectral cross-talk from one colour into the other detector gives one too, so measure it on a single-colour sample first.

<!-- examples:begin FCCS -->
## Worked examples on the template data kit: FCCS

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f15_stream_blinking.fimas`, item `blinking_two_detectors`** (a blinking signal split at random onto two detectors: G - 1 = exp(-2 k tau), k = 0.005 per tick, in the auto- and the cross-correlation)

```json
{"subtract_one":true}
```

the two detectors see the same blinking: the cross-correlation starts near 1 (exp(-2 k tau) at one tick). It returns: the result's `g_first` = 0.99 (within 0.12).

<!-- examples:end FCCS -->










<!-- parameters:begin FCCS -->
## Parameter reference: FCCS 2.1.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `channel_a` | integer | `0` |  | First detector channel |
| `channel_b` | integer | `1` |  | Second detector channel |
| `channels_per_octave` | integer | `16` |  | Multi-tau channels per register (B) |
| `fit_model` | string | `"none"` | `none`, `fcs_diff3d`, `fcs_diff3d_triplet`, `fcs_anomalous` | Fit a diffusion model to the cross curve: none, free 3-D diffusion, with triplet blinking, or anomalous. Adds a `model` column and the fitted numbers |
| `fit_w0_um` | number | `0.0` |  | Beam waist (1/e^2 radius, um): with a clock the fit also gives D = w0^2 / (4 tau_D) in um^2/s; 0 = tau_D only |
| `gate_bins` | array of integer | none |  | Optional micro-time gate [lo, hi] in TCSPC bins |
| `min_lag_ticks` | integer | `1` |  | Finest lag quantum in macro ticks |
| `n_octaves` | integer | `24` |  | Max registers; lag width doubles each |
| `subtract_one` | boolean | `false` |  | Output g_x(tau)-1 instead of g_x(tau) |
| `tick_seconds` | number | `0.0` |  | Seconds per macro tick; 0 => the file's macro clock, else acquisition time / tick span, else ticks |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end FCCS -->

<!-- speed:begin FCCS -->
## Speed and threads

**Uses every compute thread** — the multi-tau cross-correlation is shared among the threads (the registers' merge runs on one core).

**Best setting:** Settings ▸ Performance ▸ Threads at Auto (every hardware thread). Fewer threads only keep cores free for other programs while it runs. In a batch of several files the files run side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch; Auto: one per compute thread), and this step runs on one thread within each — at Auto a batch of as many files as threads uses every thread either way.
<!-- speed:end FCCS -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section)*

**Purpose.** The normalised multi-tau cross-correlation of two detector channels of one stream.

**Inputs / outputs.** Input: SPC with at least two detector channels. Output: ND, SPATIAL_FAST (τ), g_AB; with a fit a PARAMETER axis of two columns, `g_x` and `model`. The fit (2.1.0, increment 93) is FCS's `corr_fit`, shared; off (`none`) the output is 2.0.0's.

**Algorithm.** `events::correlate_multitau` with the two channel selections (see FCS).

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable (`canApply` answers by kind). 

**The clock** (shared, `event_op_common.h` `event_selection` → `event_clock`): `tick_seconds` if given; else the file's own macro clock (`root|set_file|macro_clk_ns` of a B&H `.spc`, `root|header|sync_rate_Hz` of a PicoQuant `.ptu` — the lookup SpcToScatter uses); else acquisition time / the photons' tick span; else ticks. The note names the source. Before 2.0.0 only the third rule existed: a stream covering half its collection time got ticks twice their length.

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("ch0x1 B=16 oct=24" for the defaults). Through a trial set `tick_seconds` is resolved once, on the first trial. The result's note says what was done and the headline numbers are in its metadata under `root|result|FCCS|…`.

**Edge cases.** `channel_a` = `channel_b`: refused (that is FCS). A channel with no photons: refused.

**Performance.** As FCS.

**Tests.** `tests/core/test_fccs.cpp`: co-uniform flat, coincident clusters bunched; `FitModelFitsTheCrossCurve` (one diffusing population on two detectors at random: the cross curve's fit reads N within 12 % and τ_D within 20 % of the truth, D from the waist, the curve column unchanged by the fit); `TwoDetectorsOnOneSignalGiveItsCurveWithoutAfterpulsing` (a blinking source split onto two detectors each with 3 % afterpulses: FCCS 0.98 ± 0.13, the autocorrelation of one detector higher by over 0.04 — populations 0.92–1.05 against 1.02–1.15; two independent detectors under 0.02).

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** Only the lag axis in seconds (as FCS). The values of the curve are unchanged. The clock, the note and metadata, `help_text`; the afterpulsing claim measured.

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
