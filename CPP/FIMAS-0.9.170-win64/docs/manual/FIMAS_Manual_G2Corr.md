# Photon antibunching (G2Corr)

**What it does.** Histograms the delay between every photon on detector A and every photon on detector B on the fine time (pulse number × the TCSPC range + micro time), and gives g2(0): the central peak's area over the mean area of the side peaks.

**When to use it.** Is it a single emitter? Under pulsed excitation one emitter cannot give two photons from one pulse: its central peak is missing. g2(0) below 0.5: a single emitter; about 1: many independent emitters or uncorrelated light.

**Output.** The coincidence histogram (`<item>_g2`) against delay (ns when the TCSPC bin is calibrated). `g2_zero` with its counting error `g2_se`, the central and mean side-peak coincidences and the number of pairs are in the note and under `root|result|G2Corr|…`.

**Parameters.** The Help panel (F1) has each in full, with the measurements behind the defaults.

| parameter | default | what it is |
|---|---|---|
| `channel_a` | 0 | First detector channel |
| `channel_b` | 1 | Second detector channel |
| `gate_bins` | — | Optional micro-time gate [lo, hi] in TCSPC bins |
| `n_micro_per_macro` | 0 | TCSPC bins per macro tick (0 => the TCSPC axis size). Assumes macro = pulse index. |
| `time_range_s` | — | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | — | The same range in macro ticks; when given, time_range_s is ignored |
| `window_pulses` | 5 | How many whole side peaks (pulse periods) each side of zero delay |

**A stretch of the recording.** `time_range_s: [start, end]` uses only the photons between two times, counted in seconds from the first photon (`[2.5, -1]` = from 2.5 s to the end); `time_range_ticks` is the same in macro ticks. The result's note gives the range and how many photons were in it. For a region of a scanned image, select the ROI(s) on the item before opening the dialog: it then shows *Restrict to selected ROI*, ticked, and only the photons recorded inside are used (a region is visited once per frame — its photons come in runs a frame apart).

**Tips.** It assumes the macro time counts laser pulses (PicoQuant T3; B&H with the macro clock on SYNC) and the TCSPC range is one pulse period — refused when the file says otherwise. The peaks must not overlap: a decay filling the TCSPC range smears the neighbouring peaks into the central window (a perfect single emitter then reads 0.28); gate to the early part of the decay. With no coincidence in any side peak g2(0) is not defined.

## At a glance

**What it is for.** The coincidence histogram between two detectors under pulsed excitation, and from it g2(0): the central peak's area over the mean area of the side peaks. It takes photon (SPC) event data with at least two detector channels and a TCSPC axis.

**When to use it — and when not.** The question it answers is in *When to use it* above. It assumes that the macro time counts laser pulses and that the TCSPC range is one pulse period. For the correlation of two detectors over the macro time use `FCCS`. The operation refuses the same channel twice: the dead time and afterpulsing of one detector would fake or hide the central peak. It refuses a file whose recorded macro tick is not its pulse period, unless `n_micro_per_macro` is set. It also refuses data that is not a photon stream, a channel with no photon, and a time range or region that holds no photon. The reason is shown where the operation was run.

**Choosing the parameters.** `channel_a` and `channel_b` are the two detectors, 0 and 1 by default. `window_pulses` (default 5) is the number of whole side peaks each side of zero delay: more peaks average the reference better. Set `gate_bins` to the early part of the decay when the lifetime is a large fraction of the pulse period, so that the peaks do not overlap. Leave `n_micro_per_macro` at 0 when the TCSPC range is one pulse period. The rest are in the *Parameter reference* below.

**What you get, and how to read it.** One histogram, `<item>_g2`: coincidences against delay, in ns when the TCSPC bin is calibrated and in bins otherwise. The note and the metadata (`root|result|G2Corr|…`) carry `g2_zero`, its counting error `g2_se`, `central`, `side_mean` and `pairs`. The note also says whether the file confirms that its macro tick is the pulse period, or that this was assumed. A table whose photons are not in arrival order is put in order first, and the note says so. Two readings go wrong, both in *Tips* above. A blank g2(0) is not 0: with no coincidence in any side peak there is no reference. Overlapping peaks raise g2(0): a perfect single emitter whose photons fill the TCSPC range reads 0.28.

<!-- examples:begin G2Corr -->
## Worked examples on the template data kit: G2Corr

*Generated from the kit's recipes (`fimas_kit --manuals`); `fimas_kit --out DIR` writes the files, and `test_kit_sweep` checks every number below on each build.*

**`f13_stream_pulsed.fimas`, item `single_emitter`** (pulsed excitation on two detectors: one emitter (antibunched, g2(0) = 0) and two independent detectors (g2(0) = 1))

```json
{}
```

one emitter never gives two photons in a pulse: g2(0) near 0. It returns: the result's `g2_zero` = 0 (within 0.08).

**`f13_stream_pulsed.fimas`, item `independent_detectors`** (pulsed excitation on two detectors: one emitter (antibunched, g2(0) = 0) and two independent detectors (g2(0) = 1))

```json
{}
```

independent detectors: g2(0) = 1. It returns: the result's `g2_zero` = 1 (within 0.12).

<!-- examples:end G2Corr -->










<!-- parameters:begin G2Corr -->
## Parameter reference: G2Corr 0.1.0

*Generated from the operation's own schema (`fimas_kit --manuals`): edit the schema, not this table. A default of "none" means the parameter is unset unless given.*

| parameter | type | default | values | what it is |
| --- | --- | --- | --- | --- |
| `channel_a` | integer | `0` |  | First detector channel |
| `channel_b` | integer | `1` |  | Second detector channel |
| `gate_bins` | array of integer | none |  | Optional micro-time gate [lo, hi] in TCSPC bins |
| `n_micro_per_macro` | integer | `0` |  | TCSPC bins per macro tick (0 => the TCSPC axis size). Assumes macro = pulse index. |
| `time_range_s` | array of number | none |  | Optional [start, end] in seconds from the first photon, both included; end < 0 = to the last photon. Needs the clock |
| `time_range_ticks` | array of number | none |  | The same range in macro ticks; when given, time_range_s is ignored |
| `window_pulses` | integer | `5` |  | How many whole side peaks (pulse periods) each side of zero delay |

**Regions.** It also takes `rois` — the region(s) to restrict it to, as the viewer records them. The dialog fills this in from the selected ROI(s); for a batch, copy the step from a dialog in which the region was selected.
<!-- parameters:end G2Corr -->

<!-- speed:begin G2Corr -->
## Speed and threads

**Runs on one core** — the coincidences are counted in one pass on one core. Settings ▸ Performance ▸ Threads does not change its speed.

To use more cores, run several files as a batch: they are processed side by side, each on one thread (Settings ▸ Performance ▸ Files at once in a batch).
<!-- speed:end G2Corr -->

## Design & implementation

*(1.0.0 the event-domain family, 2026-06; 2.0.0 the §3.6 fine pass, increment 64, 2026-10-05 — MAJOR, what moves is at the end of this section; **0.1.0 since 0.2.180, increment 93** — unfinished, to be returned to, by Kai's ruling of 2026-10-14 and his rule that an operation built for future implementation is kept and shown at the lowest version number: the code is 2.0.0's, its results unchanged, the help's first line says so)*

**Purpose.** Hanbury Brown–Twiss antibunching on pulsed TCSPC data.

**Inputs / outputs.** Input: SPC with at least two detector channels and a TCSPC axis. Output: ND, SPATIAL_FAST (delay), coincidences.

**Algorithm.** `events::g2_pulsed`: the fine time of each channel's photons; a sliding window over B for each A photon (O(N + pairs)) into a histogram of half-width `window_pulses` periods + half a period, so that every side peak (centred on k periods, half a period each way) is whole; g2(0) = central area / mean side area; SE = (n / S)·√(max(C, 1) + C² / S) for central C and total side S over n peaks.

**Datatype handling.** SPC (photon event) input only — event-native: the macro-time, channel and micro-time columns are read in place through `events::EventTimeSeries`; nothing is densified to a grid. ND and scatter items are not applicable (`canApply` answers by kind).

**A stretch of the recording** (shared, `event_op_common.h` `event_selection`): `time_range_ticks` / `time_range_s` = `[start, end]` counted from the stream's first photon, both ends included, an end below 0 = the last photon. A recorded stream is in arrival order, so the range is a run of its photons — a view, nothing copied; a table whose photons are not in arrival order is put in order first (a sorted copy, since 0.2.151, and the note says so) — and the result is the one the stream cut to those photons gives, to the bit (`test_event_ops` `ATimeRangeIsTheStreamCutToIt`, all twelve ops). The clock is resolved on the whole stream BEFORE the cut (acquisition time / the span of a selection would stretch the tick). **A region** is the `rois` list a dialog injects with *Restrict to selected ROI* (`roi_contract()` = OptionalRestrict / Reduce, the protocol of `ops/roi_restrict_params.h`): the photons recorded inside the union of the XY ROIs, their three columns gathered once in arrival order — O(photons in the range), never a grid — and again exactly what the stream of those photons gives (`ARegionIsThePhotonsInsideIt`, all twelve, alone and with a time range).

**No result says why.** Every way out without a result goes through `event_fail`: the reason on the console (batch, command line) and to the progress reporter, whose last message is what a dialog shows ("The operation returned no output: …") and what the Event Analyser workspace writes in the pane (`test_event_ops` `NoResultSaysWhyToTheReporter`).

**MATLAB delta.** None: the event-domain family has no MATLAB original (`docs/FIMAS_Event_Analysers_Design.md`).

**Batch.** Fully drivable by `(name, params_json)`; `describe_params` gives a one-line summary ("ch0x1 win=5" for the defaults). The result's note says what was done and the headline numbers are in its metadata under `root|result|G2Corr|…`.

**Edge cases.** The same channel twice: refused. No TCSPC range: refused. The file's macro tick known and not its pulse period (2 % tolerance) with `n_micro_per_macro` 0: refused. No side coincidence: g2(0) and its SE NaN.

**Performance.** O(N + pairs in the window).

**Tests.** `tests/core/test_g2.cpp`: a single emitter antibunches, uncorrelated is flat (engine); the op's shape; `IndependentDetectorsGiveOneAtEveryWindow` (window_pulses 1, 2, 5: within 0.15 of 1 and 4.5 SE — it read 1.76–2.06 and 1.21–1.39 at 1 and 2); `OneEmitterWithAShortDecayReadsZero`; `WithoutASideCoincidenceItIsNotDefined`; `RefusesWhenTheFileSaysTheMacroTickIsNotThePulsePeriod`.

**2.0.0 (§3.6 increment 64, 2026-10-05) — MAJOR: a stored run re-run gives different numbers.** **What moves:** g2(0): lower by (2w − 1) / 2w — 0.90 × at the default `window_pulses` 5; the delay axis is wider (whole side peaks). A file whose macro tick is not the pulse period is now refused. Measured (m64a): two independent detectors read g2(0) = 1.88, 1.30, 1.17, 1.10, 1.05 at `window_pulses` 1, 2, 3, 5, 10 — the histogram stopped at the outermost side peak's centre, so that peak was half-counted and the mean side area was low by (2w − 1) / 2w. The window now holds whole side peaks (medians 0.993–1.001 at windows of 1 to 10, each of 20 populations within 0.91–1.09; (g2 − 1) / SE within ±2.5). g2(0) = 0 for "no side coincidence" is NaN; the counting error; the macro-tick check; `canApply` needs the TCSPC axis; the note and metadata; `help_text`; this manual (there was none).

---

*Part of the [FIMAS Operations User Manual](../FIMAS_Operations_Manual.md).*
